import csv
import io
from datetime import date

import psycopg
from fastapi import APIRouter, Depends, HTTPException, UploadFile
from pydantic import ValidationError

from database import get_connection
from dependencies import get_current_user
from schemas import Receipt, Receipt_items

router = APIRouter()


async def Sql_function(par, user):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT * "
            "FROM receipt_total "
            "WHERE receipt_id = %s AND user_id = %s AND deleted_at IS NULL",
            (par, user[0]),
        )
        receipt = cursor.fetchone()
        if receipt == None:
            raise HTTPException(status_code=404, detail="чек не найден")
        else:
            cursor.execute("SELECT *FROM Receipt_items  WHERE receipt_id = %s", (par,))
            items = cursor.fetchall()
            return {"receipt": receipt, "items": items}
    finally:
        cursor.close()
        connection.close()


@router.get("/receipts/{receipt_id}")
async def root(receipt_id: int, user=Depends(get_current_user)):
    return await Sql_function(receipt_id, user)


@router.get("/receipts")
async def get_receipts(User=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT r.*, rt.total_price FROM Receipt AS r INNER JOIN receipt_total AS rt ON r.receipt_id = rt.receipt_id WHERE r.user_id = %s AND r.deleted_at IS NULL ORDER BY r.date DESC;",
            (User[0],),
        )
        result = cursor.fetchall()
        return result
    finally:
        cursor.close()
        connection.close()


@router.post("/receipts")
async def receipts(receipt: Receipt, User=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "INSERT INTO Receipt(date,amount_position,user_id) VALUES(%s,%s,%s) RETURNING receipt_id",
            (receipt.date, len(receipt.items), User[0]),
        )
        receipt_id = cursor.fetchone()[0]

        for item in receipt.items:
            cursor.execute(
                "INSERT INTO Receipt_items(receipt_id,product_name,product_price,product_count,product_category_id,date_payment)"
                " VALUES(%s,%s,%s,%s,%s,%s)",
                (
                    receipt_id,
                    item.product_name,
                    item.product_price,
                    item.product_count,
                    item.product_category_id,
                    receipt.date,
                ),
            )
        connection.commit()
        return receipt_id

    except psycopg.errors.ForeignKeyViolation as foreign_error:
        connection.rollback()
        if (
            foreign_error.diag.constraint_name
            == "receipt_items_product_category_id_fkey"
        ):
            raise HTTPException(
                status_code=422, detail="Указанная категория не существует"
            )
        else:
            raise
    except:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()


@router.post("/receipts/upload")
async def load_csv(file: UploadFile, user=Depends(get_current_user)):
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
                        status_code=422, detail="Лишнее значение в строке CSV"
                    )
        except ValidationError:
            raise HTTPException(
                status_code=422, detail="некорректное количество товара"
            )
        if products_arr == []:
            raise HTTPException(status_code=422, detail="некорректный файл")
        else:
            receipt_item = Receipt(date=date.today(), items=products_arr)
        return await receipts(receipt_item, user)
    except UnicodeDecodeError:
        raise HTTPException(status_code=422, detail="неправильная кодировка файла")


@router.put("/receipts/{receipt_id}")
async def update_receipt(
    receipt_id: int, receipt: Receipt, user=Depends(get_current_user)
):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT * FROM Receipt WHERE receipt_id = %s AND user_id = %s AND deleted_at IS NULL",
            (receipt_id, user[0]),
        )
        result = cursor.fetchall()
        if result == []:
            raise HTTPException(
                status_code=404, detail="чек или пользователь не найден"
            )
        else:
            try:
                cursor.execute(
                    "UPDATE Receipt SET date=%s,amount_position=%s WHERE user_id = %s AND receipt_id= %s",
                    (receipt.date, len(receipt.items), user[0], receipt_id),
                )
                cursor.execute(
                    "DELETE FROM Receipt_items WHERE receipt_id = %s", (receipt_id,)
                )
                for item in receipt.items:
                    cursor.execute(
                        "INSERT INTO Receipt_items(receipt_id,product_name,product_price,product_count,product_category_id,date_payment)"
                        " VALUES(%s,%s,%s,%s,%s,%s)",
                        (
                            receipt_id,
                            item.product_name,
                            item.product_price,
                            item.product_count,
                            item.product_category_id,
                            receipt.date,
                        ),
                    )
                connection.commit()
                return receipt_id
            except:
                connection.rollback()
                raise
    except psycopg.errors.ForeignKeyViolation as foreign_error:
        connection.rollback()
        if (
            foreign_error.diag.constraint_name
            == "receipt_items_product_category_id_fkey"
        ):
            raise HTTPException(
                status_code=422, detail="Указанная категория не существует"
            )
        else:
            raise
    finally:
        cursor.close()
        connection.close()


@router.delete("/receipts/{receipt_id}")
async def delete_receipt(receipt_id: int, user=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT * FROM Receipt WHERE user_id = %s AND receipt_id = %s AND deleted_at IS NULL",
            (user[0], receipt_id),
        )
        result = cursor.fetchall()
        if result == []:
            raise HTTPException(
                status_code=404, detail="чек или пользователь не найден"
            )
        else:
            cursor.execute(
                "UPDATE Receipt SET deleted_at = NOW() WHERE receipt_id = %s",
                (receipt_id,),
            )
            connection.commit()
    finally:
        cursor.close()
        connection.close()
