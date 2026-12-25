from fastapi import FastAPI,HTTPException,Response,Cookie,Depends,Request,UploadFile
from fastapi.templating import Jinja2Templates
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from database import get_connection
from schemas import User,Register, Product_category,Receipt, Receipt_items
from datetime import date,datetime
from pydantic import ValidationError
import pwdlib
import psycopg
import secrets
import io
import csv
async def Sql_function(par,user):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            'SELECT * ' \
            'FROM receipt_total ' \
            'WHERE receipt_id = %s AND user_id = %s AND deleted_at IS NULL',
            (par,user[0])
            )
        receipt = cursor.fetchone()
        if receipt == None:
            raise HTTPException(
                status_code=404,
                detail="чек не найден"
            )
        else:
            cursor.execute('' \
            'SELECT *' \
            'FROM Receipt_items  ' \
            'WHERE receipt_id = %s', (par,))
            items = cursor.fetchall()
            return ({
                "receipt": receipt,
                "items": items
                    })
    finally:
        cursor.close()
        connection.close()


app = FastAPI()
app.mount("/static", StaticFiles(directory="static"), name="static")
templates = Jinja2Templates(directory="templates")

def get_current_user(session_cookie: str | None = Cookie(default= None)):
    if session_cookie == None:
        raise HTTPException(
            status_code=401,
            detail='Cookie отсутствуют'
        )
    else:
        connection = get_connection()
        cursor = connection.cursor()
        try:
            cursor.execute("SELECT Users.user_id,Users.role FROM sessions " \
            "INNER JOIN Users ON Users.user_id = sessions.user_id" \
            " WHERE Session_token = %s AND expires_at > NOW() ",(session_cookie,))
            result = cursor.fetchone()
            if result == None:
                raise HTTPException(
                    status_code=401,
                    detail='сессия не найдена'
                )
            else:
                return [result[0],result[1]]
        finally:
            cursor.close()
            connection.close()


async def get_current_admin(user=Depends(get_current_user)):
    if user[1] == 'Admin':
        return user
    else:
        raise HTTPException(
            status_code=403,
            detail="пользователь не администратор"
        )


@app.get("/receipts/{receipt_id}")
async def root(receipt_id: int,user=Depends(get_current_user)):
    return await Sql_function(receipt_id,user)


@app.get("/receipts")
async def get_receipts(User=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("SELECT r.*, rt.total_price FROM Receipt AS r INNER JOIN receipt_total AS rt ON r.receipt_id = rt.receipt_id WHERE r.user_id = %s AND r.deleted_at IS NULL ORDER BY r.date DESC;", (User[0],))
        result = cursor.fetchall()
        return result  
    finally:
        cursor.close()
        connection.close()

@app.get("/login")
async def login_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="login.html"
    )
@app.get("/register")
async def register_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="register.html"
    )
@app.get("/")
async def home_page(request: Request,user =  Depends(get_current_user)):
    receipts = await get_receipts(user)
    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={
            "user": user,
            "receipts": receipts
        }
    )
@app.get("/categories")
async def get_categories(User = Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute('SELECT product_category_id,product_category_name FROM Product_category WHERE is_active = TRUE')
        result = cursor.fetchall()
        return result
    finally:
        cursor.close()
        connection.close()

@app.post("/logout")
async def logout(response:Response, session_cookie: str | None = Cookie(default= None)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute('DELETE FROM sessions WHERE session_token = %s', (session_cookie,))
        connection.commit()
        response.delete_cookie("session_cookie")
    finally:
        cursor.close()
        connection.close()


@app.post("/register")
async def register(user: Register):
    
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "INSERT INTO users(user_name,user_surname, birth,user_login,role,user_password_hash) "
            "VALUES(%s,%s, %s,%s,%s,%s);",(user.user_name,user.user_surname,user.birth,user.login,'User',hash_password(user.password))
        )
        connection.commit()
    except psycopg.errors.UniqueViolation as Unique_error:
        if Unique_error.diag.constraint_name == 'users_user_login_key':
            raise HTTPException(
                status_code=409,
                detail="Этот логин уже  зарегестрирован"
            )
        raise
    finally:
        cursor.close()
        connection.close()

@app.post("/login")
async def login(user:User, response: Response):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute('SELECT  * FROM Users WHERE user_login = %s', (user.login,))
        result = cursor.fetchone()
        if result == None:
            raise HTTPException(
                status_code=401,
                detail="неверный логин или пароль"
            )
        else:
            password_hash = pwdlib.PasswordHash.recommended()
            verfy= password_hash.verify(user.password, result[6])
            if verfy == True:
                session_token = secrets.token_urlsafe(32)
                cursor.execute("INSERT INTO Sessions(session_token,user_id,created_at,expires_at) VALUES(%s,%s,NOW(),NOW() + INTERVAL ' 7 days')",(session_token,result[0]))
                connection.commit()
                response.set_cookie(key="session_cookie", value=session_token, max_age=604800,httponly=True)
            else:
                raise HTTPException(
                    status_code=401,
                    detail="неверный логин и пароль"
                )
    finally:
        cursor.close()
        connection.close()


@app.post("/categories")
async def categories(category: Product_category, user=Depends(get_current_admin), ):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("INSERT INTO Product_category(product_category_name,description) VALUES(%s,%s)",(category.product_category_name,category.description))
        connection.commit()
    finally:
        cursor.close()
        connection.close()


@app.post("/receipts")
async def receipts(receipt: Receipt,User=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("INSERT INTO Receipt(date,amount_position,user_id) VALUES(%s,%s,%s) RETURNING receipt_id",(receipt.date,len(receipt.items),User[0]))
        receipt_id = cursor.fetchone()[0]
        
        for item in receipt.items:
            cursor.execute("INSERT INTO Receipt_items(receipt_id,product_name,product_price,product_count,product_category_id,date_payment)" \
            " VALUES(%s,%s,%s,%s,%s,%s)",(receipt_id,item.product_name,item.product_price,item.product_count,item.product_category_id,receipt.date))
        connection.commit()
        return  receipt_id

    except psycopg.errors.ForeignKeyViolation as foreign_error:
        connection.rollback()
        if foreign_error.diag.constraint_name == 'receipt_items_product_category_id_fkey':
            raise HTTPException(
                status_code=422,
                detail='Указанная категория не существует'
            )
        else:
            raise
    except:
        connection.rollback()
        raise
        
    finally:
        cursor.close()
        connection.close()

@app.post("/receipts/upload")
async def load_csv(file:UploadFile, user = Depends(get_current_user)):
    content = await file.read()
    try:
        text = content.decode("utf-8-sig")
        file_items = io.StringIO(text)
        reader = csv.DictReader(file_items)
        products_arr = []
        try:
            for item in reader:
                if None not in item:
                    product = Receipt_items(**item)
                    products_arr.append(product)
                else:
                    raise HTTPException(
                        status_code=422,
                        detail='Лишнее значение в строке CSV'
                    )
        except ValidationError:
            raise HTTPException(
                status_code=422,
                detail="некорректное количество товара"
            )
        if products_arr == []:
            raise HTTPException(
                status_code=422,
                detail="некорректный файл"
            )
        else:
            receipt_item = Receipt(
                date=date.today(),
                items=products_arr
            )
        return await receipts(receipt_item,user)
    except UnicodeDecodeError:
        raise HTTPException(
            status_code=422,
            detail="неправильная кодировка файла"
        )

@app.put("/receipts/{receipt_id}")
async def update_receipt(receipt_id:int,receipt:Receipt,user = Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("SELECT * FROM Receipt WHERE receipt_id = %s AND user_id = %s AND deleted_at IS NULL",(receipt_id,user[0]))
        result = cursor.fetchall()
        if result == []:
            raise HTTPException(
                status_code=404,
                detail="чек или пользователь не найден"
            )
        else:
            try:
                cursor.execute("UPDATE Receipt SET date=%s,amount_position=%s WHERE user_id = %s AND receipt_id= %s", (receipt.date,len(receipt.items),user[0],receipt_id))
                cursor.execute("DELETE FROM Receipt_items WHERE receipt_id = %s", (receipt_id,))
                for item in receipt.items:
                    cursor.execute("INSERT INTO Receipt_items(receipt_id,product_name,product_price,product_count,product_category_id,date_payment)" \
                    " VALUES(%s,%s,%s,%s,%s,%s)",(receipt_id,item.product_name,item.product_price,item.product_count,item.product_category_id,receipt.date))
                connection.commit()
                return receipt_id
            except:
                connection.rollback()
                raise
    except psycopg.errors.ForeignKeyViolation as foreign_error:
        connection.rollback()
        if foreign_error.diag.constraint_name == 'receipt_items_product_category_id_fkey':
            raise HTTPException(
                status_code=422,
                detail='Указанная категория не существует'
            )
        else:
            raise
    finally:
            cursor.close()
            connection.close()


@app.delete("/receipts/{receipt_id}")
async def delete_receipt(receipt_id:int,user =Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("SELECT * FROM Receipt WHERE user_id = %s AND receipt_id = %s AND deleted_at IS NULL",(user[0],receipt_id))
        result = cursor.fetchall()
        if result == []:
            raise HTTPException(
                 status_code=404,
                    detail="чек или пользователь не найден"
                )
        else:
            cursor.execute("UPDATE Receipt SET deleted_at = NOW() WHERE receipt_id = %s",(receipt_id,))
            connection.commit()
    finally:
        cursor.close()
        connection.close()

@app.exception_handler(HTTPException)
async def http_exception_handler(reauest:Request, exc: HTTPException):
    return JSONResponse(
        status_code=exc.status_code,
        content={"message": exc.detail}
    )

def hash_password(pasw):
    password_hash = pwdlib.PasswordHash.recommended()
    hash_value = password_hash.hash(f"{pasw}")
    return hash_value
