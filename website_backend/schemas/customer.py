from pydantic import BaseModel, Field


class CustomerRegister(BaseModel):
    name: str = Field(min_length=2)
    phone: str = Field(min_length=10)
    password: str = Field(min_length=4)


class CustomerLogin(BaseModel):
    phone: str
    password: str


class CustomerOut(BaseModel):
    id: int
    name: str
    phone: str

    class Config:
        from_attributes = True
