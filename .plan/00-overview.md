# Stock Management Feature — Overview

## Status

| Phase | Description | Status |
|-------|-------------|--------|
| 0 | Documentation & CLAUDE.md | ✅ Done |
| 1 | Backend core (model, controller, migration) | ✅ Done |
| 2 | Backend tests | ✅ Done |
| 3 | Frontend models & services | ✅ Done |
| 4 | Frontend state & UI (Stock page, ViewsEnum, router) | ✅ Done |
| 5 | Recipe enhancement (in-stock indicators, "Add missing") | ✅ Done |
| 6 | Verify & cleanup (run tests, flutter analyze) | ⏳ Pending |

## Goal

Track pantry/fridge inventory per household. Compare recipe ingredients against stock to show which are missing.

## Data Model Summary

New table `stock_item`:
- `(household_id, item_id)` — composite primary key
- `amount` (float, nullable) — `NULL` means "in stock, quantity unknown" (binary mode)
- `unit` (str, nullable) — unit for numeric amount
- `created_at`, `updated_at` — timestamps from mixin

Numeric amount enables future threshold-based low-stock alerts.

## Backend API Summary

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/household/{id}/stock` | List all stock entries |
| POST | `/api/household/{id}/stock/{item_id}` | Add/update stock entry |
| DELETE | `/api/household/{id}/stock/{item_id}` | Remove from stock |
| GET | `/api/recipe/{id}/stock-status?household_id={id}` | Recipe items annotated with `in_stock: bool` |

## Frontend Summary

- New **"Stock"** tab in household shell (optional, like Planner/Balances)
- **Stock page**: searchable list of in-stock items, add/remove capability
- **Recipe page**: ingredient list shows checkmark for in-stock items; "Add missing" button

## Files Added/Modified

### Backend (all complete)
| File | Change |
|------|--------|
| `backend/app/models/stock.py` | New `StockItem` SQLAlchemy model |
| `backend/app/controller/stock/` | New CRUD API controller |
| `backend/migrations/versions/f3a7e1d29c84_add_stock_item.py` | DB migration |
| `backend/app/models/__init__.py` | Export `StockItem` |
| `backend/app/models/household.py` | Added `stock_items` relationship |
| `backend/app/models/item.py` | Added `stock` back-ref |
| `backend/app/controller/__init__.py` | Re-export `stockHousehold` |
| `backend/app/api/register_controller.py` | Registered stock blueprint |
| `backend/app/controller/recipe/recipe_controller.py` | Added `stock-status` endpoint |
| `backend/tests/api/test_api_stock.py` | 10 API test cases |

### Frontend (all complete)
| File | Change |
|------|--------|
| `kitchenowl/lib/models/stock_item.dart` | New Dart model |
| `kitchenowl/lib/services/api/stock.dart` | New API extension |
| `kitchenowl/lib/services/api/api_service.dart` | Export `stock.dart` |
| `kitchenowl/lib/l10n/app_en.arb` | 5 new localization strings |
| `kitchenowl/lib/cubits/stock_cubit.dart` | New stock state management |
| `kitchenowl/lib/pages/household_page/stock.dart` | New pantry UI page |
| `kitchenowl/lib/pages/household_page/_export.dart` | Export `stock.dart` |
| `kitchenowl/lib/enums/views_enum.dart` | Added `stock` view at index 4 |
| `kitchenowl/lib/pages/household_page.dart` | Added StockCubit lifecycle |
| `kitchenowl/lib/router.dart` | Added stock GoRoute |
| `kitchenowl/lib/cubits/recipe_cubit.dart` | Added stock-awareness |
| `kitchenowl/lib/pages/recipe_page.dart` | Added in-stock indicators |

## Remaining Work (Phase 6)

```bash
# Backend — must all pass
cd backend && uv run pytest tests/api/test_api_stock.py -v
cd backend && uv run pytest --cov=./ --cov-report=term   # full suite

# Frontend — must be clean
cd kitchenowl && flutter analyze
cd kitchenowl && flutter gen-l10n   # regenerate after app_en.arb changes
```

Optional Flutter unit tests to write (see `04-testing.md`):
- `test/models/stock_item_test.dart`
- `test/cubits/stock_cubit_test.dart`

## Merge Strategy

- Almost all new code is in new files
- Minimal surgical edits to existing files; all additive
- Highest conflict risk: `views_enum.dart` (index-based lists)
- Migration targets `caa4cab82b41` (current custom-branch head)

See `.plan/01-backend.md`, `.plan/02-frontend-stock.md`, `.plan/03-frontend-recipe.md`, `.plan/04-testing.md` for details.
