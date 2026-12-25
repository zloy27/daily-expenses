from fastapi import APIRouter, Depends, Request
from fastapi.templating import Jinja2Templates

from dependencies import get_current_user
from routers.receipts import get_receipts

router = APIRouter()
templates = Jinja2Templates(directory="templates")


@router.get("/login")
async def login_page(request: Request):
    return templates.TemplateResponse(request=request, name="login.html")


@router.get("/register")
async def register_page(request: Request):
    return templates.TemplateResponse(request=request, name="register.html")


@router.get("/")
async def home_page(request: Request, user=Depends(get_current_user)):
    receipts = await get_receipts(user)
    return templates.TemplateResponse(
        request=request, name="index.html", context={"user": user, "receipts": receipts}
    )
