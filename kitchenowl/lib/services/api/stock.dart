import 'dart:convert';
import 'package:kitchenowl/models/household.dart';
import 'package:kitchenowl/models/item.dart';
import 'package:kitchenowl/models/stock_item.dart';
import 'package:kitchenowl/services/api/api_service.dart';

extension StockApi on ApiService {
  static const _stockRoute = '/stock';
  static const _recipeRoute = '/recipe';

  Future<List<StockItem>?> getStockItems(Household household) async {
    final res =
        await get('${householdPath(household)}$_stockRoute');
    if (res.statusCode != 200) return null;

    final body = List.from(jsonDecode(res.body));

    return body.map((e) => StockItem.fromJson(e)).toList();
  }

  Future<StockItem?> upsertStockItem(
    Household household,
    Item item, {
    double? amount,
    String? unit,
  }) async {
    final res = await post(
      '${householdPath(household)}$_stockRoute/${item.id}',
      jsonEncode({
        if (amount != null) 'amount': amount,
        if (unit != null) 'unit': unit,
      }),
    );
    if (res.statusCode != 200) return null;

    return StockItem.fromJson(jsonDecode(res.body));
  }

  Future<bool> removeStockItem(Household household, Item item) async {
    final res =
        await delete('${householdPath(household)}$_stockRoute/${item.id}');

    return res.statusCode == 200;
  }

  Future<List<Map<String, dynamic>>?> getRecipeStockStatus(
    int recipeId,
    Household household,
  ) async {
    final res = await get(
      '$_recipeRoute/$recipeId/stock-status?household_id=${household.id}',
    );
    if (res.statusCode != 200) return null;

    final body = List.from(jsonDecode(res.body));

    return body.cast<Map<String, dynamic>>();
  }
}
