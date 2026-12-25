from pydantic import BaseModel,Field
from datetime import date,datetime


from decimal import Decimal
class User(BaseModel):
    
    login: str = Field(min_length=3)
    password: str = Field(min_length=5)

class Register(User):
    user_name: str = Field(min_length=1)
    user_surname: str = Field(min_length=1)
    birth: date

class Product_category(BaseModel):
    product_category_name: str = Field(min_length=1)
    description: str = Field(min_length=1)

class Receipt_items(BaseModel):
    product_name: str = Field(min_length=1)
    product_price: Decimal =  Field(gt=0)
    product_count: int = Field(gt=0)
    product_category_id: int


class Receipt(BaseModel):
    date: date
    items: list[Receipt_items] = Field(min_length=1)
