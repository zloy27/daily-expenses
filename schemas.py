from pydantic import BaseModel
from datetime import date,datetime

from decimal import Decimal
class User(BaseModel):
    
    login: str
    password: str

class Register(User):
    user_name: str
    user_surname: str
    birth: date

class Product_category(BaseModel):
    product_category_name: str
    description: str

class Receipt_items(BaseModel):
    product_name: str
    product_price: Decimal
    product_count: int
    product_category_id: int


class Receipt(BaseModel):
    date: date
    items: list[Receipt_items]
