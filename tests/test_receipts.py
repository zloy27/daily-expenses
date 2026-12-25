from schemas import Receipt_items,Receipt
from pydantic import ValidationError
from dependencies import get_current_admin
import pytest
from datetime import date

from fastapi import HTTPException

#коррекктность значений
def test_valid_receipt_item():
    test_receipt_items = Receipt_items(
        product_name="Молоко",
        product_price=80,
        product_count=2,
        product_category_id=1
    )
    assert test_receipt_items.product_name == "Молоко"
    assert test_receipt_items.product_price == 80
    assert test_receipt_items.product_count == 2
    assert test_receipt_items.product_category_id == 1

#отричательное значение в чеке
def test_negative_price():
    with pytest.raises(ValidationError):
        test_receipt_items = Receipt_items(
                product_name="Молоко",
                product_price=-80,
                product_count=2,
                product_category_id=1
            )
#пустой чек

def test_empty_receipt():
    with pytest.raises(ValidationError):
        test_receipt = Receipt(
            date=date.today(),
            items=[]
        )

#проверка прав администратора
@pytest.mark.anyio
async def test_admin_access():
    result = await get_current_admin([1, "Admin"])
    assert result == [1, "Admin"]

#отказ в доступе
@pytest.mark.anyio
async def test_user_access_denied():
    with pytest.raises(HTTPException) as exc:
        test_user = await get_current_admin([2, "User"])
    assert exc.value.status_code == 403
