from __future__ import annotations
from typing import Any, Self, List, TYPE_CHECKING, cast
from app import db
from app.helpers import DbModelAuthorizeMixin
from sqlalchemy.orm import Mapped

Model = db.Model
if TYPE_CHECKING:
    from app.models import Household, Item
    from app.helpers.db_model_base import DbModelBase

    Model = DbModelBase


class StockItem(Model, DbModelAuthorizeMixin):
    __tablename__ = "stock_item"

    household_id: Mapped[int] = db.Column(
        db.Integer, db.ForeignKey("household.id"), primary_key=True, index=True
    )
    item_id: Mapped[int] = db.Column(
        db.Integer, db.ForeignKey("item.id"), primary_key=True
    )
    amount: Mapped[float | None] = db.Column(db.Float, nullable=True)
    unit: Mapped[str | None] = db.Column(db.String(32), nullable=True)

    household: Mapped["Household"] = cast(
        Mapped["Household"],
        db.relationship("Household", back_populates="stock_items", uselist=False),
    )
    item: Mapped["Item"] = cast(
        Mapped["Item"],
        db.relationship("Item", back_populates="stock", uselist=False),
    )

    def obj_to_dict(
        self,
        skip_columns: list[str] | None = None,
        include_columns: list[str] | None = None,
    ) -> dict[str, Any]:
        res = super().obj_to_dict(skip_columns, include_columns)
        res["item"] = self.item.obj_to_dict()
        return res

    @classmethod
    def find_by_ids(cls, household_id: int, item_id: int) -> Self | None:
        return cls.query.filter(
            cls.household_id == household_id, cls.item_id == item_id
        ).first()

    @classmethod
    def find_item_ids_in_stock(cls, household_id: int) -> set[int]:
        rows = (
            cls.query.filter(cls.household_id == household_id)
            .with_entities(cls.item_id)
            .all()
        )
        return {r.item_id for r in rows}
