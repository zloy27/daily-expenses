import csv
import io
import os
import secrets
from datetime import date
from pathlib import Path

import psycopg
from fastapi import (
    FastAPI,
    Cookie,
    Depends,
    HTTPException,
    Request,
    Response,
    UploadFile,
)
from fastapi.responses import JSONResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb
from pwdlib import PasswordHash
from pydantic import ValidationError

from database import get_connection
from schemas import User, Register, Product_category, Receipt_items, Receipt

app = FastAPI(title="Daily Expenses")
base = Path(__file__).parent
app.mount("/static", StaticFiles(directory=base / "static"), name="static")
templates = Jinja2Templates(directory=base / "templates")
passwords = PasswordHash.recommended()


def database():
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            yield cur


@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    if request.url.path == "/" and exc.status_code == 401:
        return RedirectResponse("/login", 303)
    return JSONResponse(status_code=exc.status_code, content={"message": exc.detail})


def get_current_user(session_cookie: str | None = Cookie(None), cur=Depends(database)):
    if session_cookie:
        cur.execute(
            """SELECT user_id,user_name,role FROM sessions JOIN users USING(user_id)
            WHERE session_token=%s AND expires_at>now()""",
            (session_cookie,),
        )
        user = cur.fetchone()
        if user:
            return user
    raise HTTPException(401, "Войдите в аккаунт")


def get_current_admin(user=Depends(get_current_user)):
    if user["role"] != "Admin":
        raise HTTPException(403, "Нужны права администратора")
    return user


@app.get("/login")
@app.get("/register")
def auth_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="auth.html",
        context={"register": request.url.path == "/register"},
    )


@app.post("/register")
def register(user: Register, cur=Depends(database)):
    try:
        cur.execute(
            """INSERT INTO users(user_name,user_surname,birth,user_login,role,user_password_hash)
          VALUES(%s,%s,%s,%s,'User',%s) RETURNING user_id""",
            (
                user.user_name,
                user.user_surname,
                user.birth,
                user.login,
                passwords.hash(user.password),
            ),
        )
    except psycopg.errors.UniqueViolation:
        raise HTTPException(409, "Этот логин уже занят")
    return cur.fetchone()


@app.post("/login")
def login(user: User, response: Response, cur=Depends(database)):
    cur.execute(
        "SELECT user_id,user_password_hash FROM users WHERE user_login=%s",
        (user.login,),
    )
    found = cur.fetchone()
    if not found or not passwords.verify(user.password, found["user_password_hash"]):
        raise HTTPException(401, "Неверный логин или пароль")
    token = secrets.token_urlsafe(32)
    cur.execute(
        """INSERT INTO sessions(session_token,user_id,created_at,expires_at)
        VALUES(%s,%s,now(),now()+interval '7 days')""",
        (token, found["user_id"]),
    )
    cur.connection.commit()
    response.set_cookie(
        "session_cookie",
        token,
        max_age=604800,
        httponly=True,
        secure=os.getenv("COOKIE_SECURE") == "1",
        samesite="lax",
    )
    return {"ok": True}


@app.post("/logout")
def logout(
    response: Response, session_cookie: str | None = Cookie(None), cur=Depends(database)
):
    cur.execute("DELETE FROM sessions WHERE session_token=%s", (session_cookie,))
    response.delete_cookie("session_cookie")
    return {"ok": True}


@app.get("/categories")
def categories(user=Depends(get_current_user), cur=Depends(database)):
    cur.execute(
        "SELECT * FROM product_category WHERE is_active ORDER BY product_category_name"
    )
    return cur.fetchall()


@app.post("/categories")
def create_category(
    category: Product_category, user=Depends(get_current_admin), cur=Depends(database)
):
    try:
        cur.execute(
            "INSERT INTO product_category(product_category_name,description) VALUES(%s,%s) RETURNING *",
            (category.product_category_name, category.description),
        )
    except psycopg.errors.UniqueViolation:
        raise HTTPException(409, "Такая категория уже есть")
    return cur.fetchone()


@app.get("/")
def home(request: Request, user=Depends(get_current_user), cur=Depends(database)):
    return templates.TemplateResponse(
        request=request,
        name="receipts.html",
        context={
            "user": user,
            "categories": categories(user, cur),
            "today": date.today().isoformat(),
        },
    )


@app.get("/receipts")
def receipts(user=Depends(get_current_user), cur=Depends(database)):
    cur.execute(
        """SELECT receipt_id,date,total_price,amount_position,file_id FROM receipt_total
        WHERE user_id=%s AND deleted_at IS NULL ORDER BY date DESC,receipt_id DESC""",
        (user["user_id"],),
    )
    return cur.fetchall()


def require_receipt(row):
    if not row:
        raise HTTPException(404, "Чек не найден")
    return row


@app.get("/receipts/{receipt_id}")
def get_receipt(receipt_id: int, user=Depends(get_current_user), cur=Depends(database)):
    cur.execute(
        """SELECT receipt_id,date,total_price FROM receipt_total
        WHERE receipt_id=%s AND user_id=%s AND deleted_at IS NULL""",
        (receipt_id, user["user_id"]),
    )
    row = require_receipt(cur.fetchone())
    cur.execute(
        """SELECT product_name,product_count,product_price,product_category_id
        FROM receipt_items WHERE receipt_id=%s ORDER BY position_id""",
        (receipt_id,),
    )
    row["items"] = cur.fetchall()
    return row


def save_receipt(receipt, user, cur, rid=None, filename=None):
    goods = Jsonb([item.model_dump(mode="json") for item in receipt.items])
    try:
        if rid is None:
            cur.execute(
                "SELECT add_receipt(%s,%s,%s,%s) AS receipt_id",
                (user["user_id"], receipt.date, goods, filename),
            )
        else:
            cur.execute(
                "SELECT receipt_id FROM edit_receipt(%s,%s,%s,%s)",
                (user["user_id"], rid, receipt.date, goods),
            )
        result = require_receipt(cur.fetchone())
        cur.connection.commit()
        return result["receipt_id"]
    except (psycopg.IntegrityError, psycopg.errors.RaiseException):
        raise HTTPException(422, "Проверьте категорию, цену и количество товара")


@app.post("/receipts")
def create_receipt(
    receipt: Receipt, user=Depends(get_current_user), cur=Depends(database)
):
    return save_receipt(receipt, user, cur)


def parse_csv(raw: bytes):
    if len(raw) > 1000000:
        raise HTTPException(413, "Размер файла превышает 1 МБ")
    try:
        text = raw.decode("utf-8-sig")
        reader = csv.DictReader(io.StringIO(text, newline=""), strict=True)
        if sorted(reader.fieldnames or []) != sorted(Receipt_items.model_fields):
            raise HTTPException(422, "Проверьте названия столбцов CSV")
        items = []
        for row in reader:
            if None in row or len(items) >= 300:
                raise HTTPException(422, "Лишние столбцы или больше 300 товаров")
            items.append(Receipt_items(**row))
        return Receipt(date=date.today(), items=items)
    except (ValidationError, UnicodeError, csv.Error):
        raise HTTPException(422, "Проверьте товары и кодировку UTF-8")


@app.post("/receipts/upload")
def load_csv(file: UploadFile, user=Depends(get_current_user), cur=Depends(database)):
    name = Path(file.filename or "").name
    if not name.lower().endswith(".csv"):
        raise HTTPException(422, "Выберите файл CSV")
    return save_receipt(parse_csv(file.file.read(1000001)), user, cur, filename=name)


@app.put("/receipts/{receipt_id}")
def update_receipt(
    receipt_id: int,
    receipt: Receipt,
    user=Depends(get_current_user),
    cur=Depends(database),
):
    return save_receipt(receipt, user, cur, rid=receipt_id)


@app.delete("/receipts/{receipt_id}")
def delete_receipt(
    receipt_id: int, user=Depends(get_current_user), cur=Depends(database)
):
    cur.execute(
        """UPDATE receipt SET deleted_at=now() WHERE receipt_id=%s
        AND user_id=%s AND deleted_at IS NULL RETURNING receipt_id""",
        (receipt_id, user["user_id"]),
    )
    return require_receipt(cur.fetchone())


@app.get("/summary")
def summary(month: date, user=Depends(get_current_user), cur=Depends(database)):
    cur.execute(
        """SELECT c.product_category_name AS name,sum(i.product_price*i.product_count) AS total
        FROM receipt r JOIN receipt_items i USING(receipt_id) JOIN product_category c USING(product_category_id)
        WHERE r.deleted_at IS NULL AND r.user_id=%s AND date_trunc('month',r.date)=date_trunc('month',%s::date)
        GROUP BY c.product_category_id ORDER BY total DESC""",
        (user["user_id"], month),
    )
    return cur.fetchall()
