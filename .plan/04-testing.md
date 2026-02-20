# Testing Plan — Stock Management Feature

## Backend Tests (`backend/tests/api/test_api_stock.py`) — ✅ Written

### Fixtures Used
Reuses existing conftest fixtures: `user_client_with_household`, `household_id`, `item_id`, `recipe_with_items`

### Test Cases (all 10 implemented)

| # | Test | Assertion |
|---|------|-----------|
| 1 | `test_get_empty_stock` | GET returns `[]` |
| 2 | `test_add_stock_item_with_amount` | POST `{amount: 2.5, unit: "kg"}` → correct data |
| 3 | `test_add_stock_item_binary` | POST `{}` → `amount: null` |
| 4 | `test_update_stock_item` | POST twice → updates existing entry, list stays length 1 |
| 5 | `test_get_stock_items` | GET after adding → list with 1 item |
| 6 | `test_remove_stock_item` | DELETE then GET → `[]` |
| 7 | `test_remove_nonexistent_stock_item` | DELETE → 404 |
| 8 | `test_recipe_stock_status_in_stock` | Add item to stock, GET stock-status → `in_stock: true` |
| 9 | `test_recipe_stock_status_not_in_stock` | Without adding, GET → `in_stock: false` |
| 10 | `test_cross_household_access_blocked` | POST with item from different household → 400 or 403 |

### Running — ⏳ Not yet verified
```bash
cd backend && uv run pytest tests/api/test_api_stock.py -v
```

## Flutter Unit Tests — ⏳ Not yet written

### `kitchenowl/test/models/stock_item_test.dart`
- `fromJson` round-trip with amount and unit
- `fromJson` with null amount/unit
- `toJson` correctness

### `kitchenowl/test/cubits/stock_cubit_test.dart`
- Initial state is `LoadingStockState`
- Successful refresh emits `StockState`
- `isInStock` returns true for tracked item
- `isInStock` returns false for untracked item

### Running Flutter tests
```bash
cd kitchenowl && flutter test
cd kitchenowl && flutter analyze
cd kitchenowl && flutter gen-l10n   # regenerate l10n after app_en.arb edits
```

## Manual End-to-End Scenarios — ⏳ Not yet verified

1. Add flour to stock → appears in Stock tab
2. Remove flour from stock → disappears from Stock tab
3. Open recipe with flour → flour shows in-stock checkmark
4. Open recipe with missing eggs → eggs show no indicator
5. Tap "Add missing" → only eggs added to shopping list, flour skipped
6. Two households: stock in A does not appear in B
7. Web browser: all features work
8. Android emulator: all features work
9. Offline mode: add/remove buttons are disabled, stock tab shows cached data
