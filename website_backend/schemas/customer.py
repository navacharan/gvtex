import re
from pydantic import BaseModel, Field, field_validator


class CustomerRegister(BaseModel):
    name: str = Field(min_length=2, max_length=11)
    phone: str = Field(min_length=10, max_length=10)
    password: str = Field(min_length=8)

    @field_validator("phone")
    @classmethod
    def valid_phone(cls, v: str) -> str:
        if not re.fullmatch(r"\d{10}", v.strip()):
            raise ValueError("Mobile number must be exactly 10 digits")
        return v.strip()

    @field_validator("password")
    @classmethod
    def strong_password(cls, v: str) -> str:
        if not (
            re.search(r"[A-Z]", v)
            and re.search(r"\d", v)
            and re.search(r"[^A-Za-z0-9]", v)
        ):
            raise ValueError(
                "Password must have 8+ chars, 1 uppercase, 1 number & 1 special character"
            )
        return v


class CustomerLogin(BaseModel):
    phone: str
    password: str


class CustomerOut(BaseModel):
    id: int
    name: str
    phone: str

    class Config:
        from_attributes = True
