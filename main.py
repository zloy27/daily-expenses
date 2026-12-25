from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles

from routers import auth, categories, pages, receipts

app = FastAPI()
app.mount("/static", StaticFiles(directory="static"), name="static")

app.include_router(auth.router)
app.include_router(receipts.router)
app.include_router(categories.router)
app.include_router(pages.router)


@app.exception_handler(HTTPException)
async def http_exception_handler(reauest: Request, exc: HTTPException):
    return JSONResponse(status_code=exc.status_code, content={"message": exc.detail})
