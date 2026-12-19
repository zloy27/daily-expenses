from datetime import date
from decimal import Decimal
from pydantic import BaseModel, Field, PastDate, StringConstraints
from typing import Annotated

# PostgreSQL не принимает нулевой символ в текстовых полях.
TEXT_PATTERN = r'^[^\x00]*$'

Name = Annotated[
    str, StringConstraints(strip_whitespace=True, pattern=TEXT_PATTERN, min_length=1, max_length=80)
]


class User(BaseModel):
    login: Annotated[
        str, StringConstraints(strip_whitespace=True, pattern=TEXT_PATTERN, min_length=1, max_length=64)
    ]
    password: str = Field(min_length=1, max_length=128)


class Register(User):
    user_name: Name
    user_surname: Name
    birth: PastDate
    password: str = Field(min_length=8, max_length=128)


class Product_category(BaseModel):
    product_category_name: Name
    description: str = Field(default="", max_length=500, pattern=TEXT_PATTERN)


class Receipt_items(BaseModel):
    product_name: Name
    product_price: Decimal = Field(gt=0, max_digits=12, decimal_places=2)
    product_count: int = Field(gt=0, le=100000)
    product_category_id: int = Field(gt=0, le=2147483647)


class Receipt(BaseModel):
    date: date
    items: list[Receipt_items] = Field(min_length=1, max_length=300)
