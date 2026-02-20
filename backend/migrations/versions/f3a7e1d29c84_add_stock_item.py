"""Add stock_item table for pantry/stock management

Revision ID: f3a7e1d29c84
Revises: caa4cab82b41
Create Date: 2026-02-20 12:00:00.000000

"""

from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision = "f3a7e1d29c84"
down_revision = "caa4cab82b41"
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        "stock_item",
        sa.Column(
            "household_id",
            sa.Integer(),
            sa.ForeignKey("household.id"),
            primary_key=True,
            nullable=False,
        ),
        sa.Column(
            "item_id",
            sa.Integer(),
            sa.ForeignKey("item.id"),
            primary_key=True,
            nullable=False,
        ),
        sa.Column("amount", sa.Float(), nullable=True),
        sa.Column("unit", sa.String(length=32), nullable=True),
        sa.Column("created_at", sa.DateTime(), nullable=True),
        sa.Column("updated_at", sa.DateTime(), nullable=True),
    )
    with op.batch_alter_table("stock_item", schema=None) as batch_op:
        batch_op.create_index(
            batch_op.f("ix_stock_item_household_id"), ["household_id"], unique=False
        )


def downgrade():
    with op.batch_alter_table("stock_item", schema=None) as batch_op:
        batch_op.drop_index(batch_op.f("ix_stock_item_household_id"))
    op.drop_table("stock_item")
