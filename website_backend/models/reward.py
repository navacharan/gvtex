from datetime import datetime
from sqlalchemy import Column, DateTime, Integer, String
from database import Base


class RewardAccount(Base):
    __tablename__ = "reward_accounts"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    phone = Column(String(32), nullable=False, unique=True, index=True)
    points = Column(Integer, nullable=False, default=0)
    referral_code = Column(String(32), nullable=False, unique=True)
    updated_at = Column(
        DateTime, default=datetime.utcnow, onupdate=datetime.utcnow
    )


class RewardTransaction(Base):
    __tablename__ = "reward_transactions"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    phone = Column(String(32), nullable=False, index=True)
    points_delta = Column(Integer, nullable=False)
    reason = Column(String(160), nullable=False)
    order_id = Column(Integer, nullable=True, unique=True)
    coupon_code = Column(String(64), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
