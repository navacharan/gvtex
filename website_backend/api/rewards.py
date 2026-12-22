import uuid
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
from database import get_db
from models.reward import RewardAccount, RewardTransaction

router = APIRouter(prefix="/api/rewards", tags=["Rewards"])


class RedeemRequest(BaseModel):
    phone: str
    points_cost: int = Field(gt=0)
    coupon_title: str


def get_or_create_account(db: Session, phone: str) -> RewardAccount:
    acc = db.query(RewardAccount).filter(RewardAccount.phone == phone).first()
    if not acc:
        suffix = phone[-4:] if len(phone) >= 4 else uuid.uuid4().hex[:4].upper()
        acc = RewardAccount(
            phone=phone,
            points=0,
            referral_code=f"GVTEX{suffix}",
        )
        db.add(acc)
        db.commit()
        db.refresh(acc)
    return acc


@router.get("/{phone}")
def get_rewards(phone: str, db: Session = Depends(get_db)):
    acc = get_or_create_account(db, phone.strip())
    history = (
        db.query(RewardTransaction)
        .filter(RewardTransaction.phone == phone.strip())
        .order_by(RewardTransaction.created_at.desc())
        .limit(20)
        .all()
    )
    return {
        "phone": acc.phone,
        "points": acc.points,
        "referral_code": acc.referral_code,
        "history": [
            {
                "id": h.id,
                "points_delta": h.points_delta,
                "reason": h.reason,
                "coupon_code": h.coupon_code,
                "created_at": h.created_at.isoformat(),
            }
            for h in history
        ],
    }


@router.post("/redeem")
def redeem_points(payload: RedeemRequest, db: Session = Depends(get_db)):
    acc = get_or_create_account(db, payload.phone.strip())
    if acc.points < payload.points_cost:
        raise HTTPException(
            status_code=400, detail="Not enough reward points to redeem"
        )
    acc.points -= payload.points_cost
    code = f"GVTEX-{uuid.uuid4().hex[:6].upper()}"
    db.add(
        RewardTransaction(
            phone=acc.phone,
            points_delta=-payload.points_cost,
            reason=f"Redeemed: {payload.coupon_title}",
            coupon_code=code,
        )
    )
    db.commit()
    return {"redeemed": True, "coupon_code": code, "remaining_points": acc.points}
