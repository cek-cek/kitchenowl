# Frontend Stock Page PRD — ✅ Complete

## Model (`kitchenowl/lib/models/stock_item.dart`)

```dart
class StockItem extends Equatable {
  final int householdId;
  final Item item;
  final double? amount;
  final String? unit;
}
```

## API Extension (`kitchenowl/lib/services/api/stock.dart`)

Extends `ApiService` with:
- `getStockItems(Household)` → `Future<List<StockItem>?>`
- `upsertStockItem(Household, Item, {amount, unit})` → `Future<StockItem?>`
- `removeStockItem(Household, Item)` → `Future<bool>`
- `getRecipeStockStatus(int recipeId, Household)` → `Future<List<Map<String, dynamic>>?>`

## StockCubit (`kitchenowl/lib/cubits/stock_cubit.dart`)

States:
- `LoadingStockState` — initial
- `StockState({List<StockItem> stockItems})` — loaded
- `StockErrorState` — failed

Methods:
- `refresh()` — fetch from API
- `addOrUpdate(Item, {amount, unit})` — POST then refresh
- `remove(Item)` — DELETE then refresh
- `isInStock(Item)` — check state

## Stock Page (`kitchenowl/lib/pages/household_page/stock.dart`)

Structure:
- `SafeArea` with `RefreshIndicator`
- Header row: "Stock" title + add button (disabled when offline)
- Empty state: icon + `stockEmpty` message
- `SliverList.builder` for stock items
- Each item: icon, name, optional "X unit" subtitle, remove button
- Add button opens Flutter `SearchDelegate` for item search

## ViewsEnum (`kitchenowl/lib/enums/views_enum.dart`)

Added `stock` at index 4 (before `more`):
- `toLocalizedString`: `loc.stock`
- `toLocalizedShortString`: `loc.stock`
- `toIcon`: `Icons.inventory_2_outlined`
- `toSelectedIcon`: `Icons.inventory_2_rounded`
- `isOptional`: `true` (optional like planner/balances)
- `parse()`: `case 'stock': return ViewsEnum.stock;`
- `isViewActive()`: always returns `true`

## HouseholdPage (`kitchenowl/lib/pages/household_page.dart`)

- Added `stockCubit` field, initialized/closed in `initState`/`dispose`
- Provided via `MultiBlocProvider`
- `_onItemTapped` handles `ViewsEnum.stock`
- `didPopNext` and `initState` refresh on stock path

## Router (`kitchenowl/lib/router.dart`)

Added GoRoute:
```dart
GoRoute(
  path: "stock",
  pageBuilder: (context, state) => FadeThroughTransitionPage(
    key: state.pageKey,
    name: state.name,
    child: const StockPage(),
  ),
),
```

## Localization Strings Added (`app_en.arb`)

- `stock` → "Stock"
- `stockEmpty` → "No items in stock yet. Add items to track your pantry."
- `addMissingIngredients` → "Add missing to list"
- `removeFromStock` → "Remove from stock"
- `addToStock` → "Add to stock"
