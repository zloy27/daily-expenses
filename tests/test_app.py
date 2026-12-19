from datetime import date
import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient
from main import app, parse_csv, get_current_admin
from schemas import Receipt_items
from pydantic import ValidationError

header = "product_name,product_price,product_count,product_category_id\n"

def test_csv():
    receipt=parse_csv((header+"Молоко,80.50,2,1\nХлеб,50,1,1").encode("utf-8-sig"))
    assert receipt.date==date.today()
    assert sum(i.product_price*i.product_count for i in receipt.items)==211

@pytest.mark.parametrize("data",["",header,header+"A,80,no,1",header+"A,80,2,1\nB,-5,1,1","x,y\n1,2"])
def test_invalid_csv(data):
    with pytest.raises(HTTPException) as error:
        parse_csv(data.encode())
    assert error.value.status_code==422

def test_count():
    with pytest.raises(ValidationError):
        Receipt_items(product_name="Чай",product_price=80,product_count=0,product_category_id=1)

def test_admin():
    assert get_current_admin({"role":"Admin"})["role"]=="Admin"

def test_access_denied():
    with pytest.raises(HTTPException) as error:
        get_current_admin({"role":"User"})
    assert error.value.status_code==403

def test_login_template():
    assert "Вход в аккаунт" in TestClient(app).get("/login").text



def test_null_character_in_product_name():
    with pytest.raises(ValidationError) as error:
        Receipt_items(product_name="Мо\x00локо", product_price=80, product_count=1, product_category_id=1)
    assert error.value.errors()[0]["loc"] == ("product_name",)


def test_null_character_in_csv():
    with pytest.raises(HTTPException) as error:
        parse_csv((header + "Мо\x00локо,80,2,1").encode())
    assert error.value.status_code == 422
