# Frontend Recipe Enhancement PRD — ✅ Complete

## RecipeCubit Changes (`kitchenowl/lib/cubits/recipe_cubit.dart`)

### New Field in `RecipeState`
```dart
final Set<int> inStockItemIds;  // default: const {}
```

### New Helper Methods
```dart
bool isItemInStock(RecipeItem item) =>
    item.id != null && inStockItemIds.contains(item.id);

bool get hasMissingRequired =>
    recipe.items.any((e) => !e.optional && !isItemInStock(e));
```

### Updated `refresh()` Method
After loading recipe and resolving household, fetches stock status:
```dart
if (resolvedHousehold != null && !App.isOffline) {
  final stockStatus = await ApiService.getInstance()
      .getRecipeStockStatus(recipe.id!, resolvedHousehold);
  if (stockStatus != null && !isClosed) {
    final inStockIds = stockStatus
        .where((e) => e['in_stock'] == true)
        .map<int>((e) => e['id'] as int)
        .toSet();
    emit(state.copyWith(inStockItemIds: inStockIds));
  }
}
```

### New Method `addMissingItemsToList`
```dart
Future<void> addMissingItemsToList([ShoppingList? shoppingList]) async {
  // Adds only non-optional items not in stock to the list
}
```

## RecipePage Changes (`kitchenowl/lib/pages/recipe_page.dart`)

### Ingredient In-Stock Indicator
Both required and optional `SliverItemGridList` now have `extraOption`:
```dart
extraOption: state.inStockItemIds.isNotEmpty
    ? (item) => state.isItemInStock(item)
        ? const Icon(Icons.check_circle_rounded, color: Colors.green)
        : const SizedBox.shrink()
    : null,
```
Only shown when stock data was actually loaded.

### "Add Missing to List" Button
Shown in footer when stock data is loaded and some required items are missing:
```dart
if (state.isOwningHousehold &&
    state.household!.defaultShoppingList != null &&
    state.inStockItemIds.isNotEmpty &&
    state.hasMissingRequired)
  Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: OutlinedButton.icon(
      onPressed: cubit.addMissingItemsToList,
      icon: const Icon(Icons.playlist_add_check_rounded),
      label: Text(AppLocalizations.of(context)!.addMissingIngredients),
    ),
  ),
```
