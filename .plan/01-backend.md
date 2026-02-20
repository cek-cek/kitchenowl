# Backend PRD — Stock Management — ✅ Complete

## StockItem Model (`backend/app/models/stock.py`)

- Table: `stock_item`
- Composite PK: `(household_id, item_id)`
- Fields: `amount` (float, nullable), `unit` (str(32), nullable), timestamps
- `DbModelAuthorizeMixin` provides household-based authorization checks
- `all_from_household(household_id)` inherited from `DbModelBase`
- Custom methods: `find_by_ids`, `find_item_ids_in_stock`
- `obj_to_dict()` includes nested `item` dict

## Household/Item Changes

- `household.py`: Added `stock_items` relationship (1:M, cascade delete)
- `item.py`: Added `stock` back-ref (0:1, cascade delete)

## Controller (`backend/app/controller/stock/`)

- `schemas.py`: `UpsertStockItem` schema with optional `amount` and `unit`
- `stock_controller.py`:
  - `GET ""` → list stock items
  - `POST "/<item_id>"` → upsert stock item
  - `DELETE "/<item_id>"` → remove stock item
- Blueprint: `stockHousehold` registered at `/api/household/{id}/stock`

## Recipe stock-status Endpoint

Added to `backend/app/controller/recipe/recipe_controller.py`:
- Route: `GET /api/recipe/{id}/stock-status?household_id={id}`
- Auth: JWT required; non-admins must be household members
- Returns: recipe items with `in_stock: bool` field appended
- Separate from household-scoped routes because recipe may be public

## Migration (`backend/migrations/versions/f3a7e1d29c84_add_stock_item.py`)

- `down_revision = 'caa4cab82b41'`
- Creates `stock_item` table with FK constraints and household_id index
- `downgrade()` drops the table

## Running

```bash
cd backend
uv run flask db upgrade    # Apply migration
uv run pytest tests/api/test_api_stock.py -v   # Stock tests only
```
