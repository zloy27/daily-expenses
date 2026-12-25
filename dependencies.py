from fastapi import Cookie, Depends, HTTPException

from database import get_connection


def get_current_user(session_cookie: str | None = Cookie(default=None)):
    if session_cookie == None:
        raise HTTPException(status_code=401, detail="Cookie отсутствуют")
    else:
        connection = get_connection()
        cursor = connection.cursor()
        try:
            cursor.execute(
                "SELECT Users.user_id,Users.role FROM sessions "
                "INNER JOIN Users ON Users.user_id = sessions.user_id"
                " WHERE Session_token = %s AND expires_at > NOW() ",
                (session_cookie,),
            )
            result = cursor.fetchone()
            if result == None:
                raise HTTPException(status_code=401, detail="сессия не найдена")
            else:
                return [result[0], result[1]]
        finally:
            cursor.close()
            connection.close()


async def get_current_admin(user=Depends(get_current_user)):
    if user[1] == "Admin":
        return user
    else:
        raise HTTPException(status_code=403, detail="пользователь не администратор")
