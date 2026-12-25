import secrets

import psycopg
import pwdlib
from fastapi import APIRouter, Cookie, HTTPException, Response

from database import get_connection
from schemas import Register, User

router = APIRouter()


def hash_password(pasw):
    password_hash = pwdlib.PasswordHash.recommended()
    hash_value = password_hash.hash(f"{pasw}")
    return hash_value


@router.post("/register")
async def register(user: Register):

    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "INSERT INTO users(user_name,user_surname, birth,user_login,role,user_password_hash) "
            "VALUES(%s,%s, %s,%s,%s,%s);",
            (
                user.user_name,
                user.user_surname,
                user.birth,
                user.login,
                "User",
                hash_password(user.password),
            ),
        )
        connection.commit()
    except psycopg.errors.UniqueViolation as Unique_error:
        if Unique_error.diag.constraint_name == "users_user_login_key":
            raise HTTPException(
                status_code=409, detail="Этот логин уже  зарегестрирован"
            )
        raise
    finally:
        cursor.close()
        connection.close()


@router.post("/login")
async def login(user: User, response: Response):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute("SELECT  * FROM Users WHERE user_login = %s", (user.login,))
        result = cursor.fetchone()
        if result == None:
            raise HTTPException(status_code=401, detail="неверный логин или пароль")
        else:
            password_hash = pwdlib.PasswordHash.recommended()
            verfy = password_hash.verify(user.password, result[6])
            if verfy == True:
                session_token = secrets.token_urlsafe(32)
                cursor.execute(
                    "INSERT INTO Sessions(session_token,user_id,created_at,expires_at) VALUES(%s,%s,NOW(),NOW() + INTERVAL ' 7 days')",
                    (session_token, result[0]),
                )
                connection.commit()
                response.set_cookie(
                    key="session_cookie",
                    value=session_token,
                    max_age=604800,
                    httponly=True,
                )
            else:
                raise HTTPException(status_code=401, detail="неверный логин и пароль")
    finally:
        cursor.close()
        connection.close()


@router.post("/logout")
async def logout(response: Response, session_cookie: str | None = Cookie(default=None)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "DELETE FROM sessions WHERE session_token = %s", (session_cookie,)
        )
        connection.commit()
        response.delete_cookie("session_cookie")
    finally:
        cursor.close()
        connection.close()
