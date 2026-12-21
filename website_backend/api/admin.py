import os
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

router = APIRouter(prefix="/api/admin", tags=["Admin Auth"])


class AdminLoginRequest(BaseModel):
    username: str
    password: str


@router.post("/login")
def admin_login(payload: AdminLoginRequest):
    expected_user = os.getenv("ADMIN_USERNAME", "nava")
    expected_pass = os.getenv("ADMIN_PASSWORD", "Navas143@")
    if payload.username != expected_user or payload.password != expected_pass:
        raise HTTPException(
            status_code=401, detail="Invalid username or password"
        )
    return {"authenticated": True, "username": payload.username}
