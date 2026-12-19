import psycopg
from pathlib import Path
import secrets
from database import get_connection
from pwdlib import PasswordHash

if __name__ == "__main__":
    with get_connection() as db:
        if db.execute(
            "SELECT EXISTS(SELECT FROM users) OR EXISTS(SELECT FROM product_category)"
        ).fetchone()[0]:
            raise SystemExit("Нужна новая база с пустыми таблицами")
        passwords = {key: secrets.token_urlsafe(12) for key in ("demo", "admin")}
        hasher = PasswordHash.recommended()
        psycopg.ClientCursor(db).execute(
            Path("db/seed.sql").read_text(encoding="utf-8"),
            {k: hasher.hash(v) for k, v in passwords.items()},
            prepare=False,
        )
    print("demo1", passwords["demo"], "demo10", passwords["admin"])
