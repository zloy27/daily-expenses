from fastapi import APIRouter, Depends

from database import get_connection
from dependencies import get_current_admin, get_current_user
from schemas import Product_category

router = APIRouter()


@router.get("/categories")
async def get_categories(User=Depends(get_current_user)):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "SELECT product_category_id,product_category_name FROM Product_category WHERE is_active = TRUE"
        )
        result = cursor.fetchall()
        return result
    finally:
        cursor.close()
        connection.close()


@router.post("/categories")
async def categories(
    category: Product_category,
    user=Depends(get_current_admin),
):
    connection = get_connection()
    cursor = connection.cursor()
    try:
        cursor.execute(
            "INSERT INTO Product_category(product_category_name,description) VALUES(%s,%s)",
            (category.product_category_name, category.description),
        )
        connection.commit()
    finally:
        cursor.close()
        connection.close()
