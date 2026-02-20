import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kitchenowl/models/household.dart';
import 'package:kitchenowl/models/item.dart';
import 'package:kitchenowl/models/stock_item.dart';
import 'package:kitchenowl/services/api/api_service.dart';

class StockCubit extends Cubit<StockState> {
  final Household household;

  StockCubit(this.household) : super(const LoadingStockState());

  Future<void> refresh() async {
    final items = await ApiService.getInstance().getStockItems(household);
    if (items == null) {
      emit(const StockErrorState());
    } else {
      emit(StockState(stockItems: items));
    }
  }

  Future<void> addOrUpdate(
    Item item, {
    double? amount,
    String? unit,
  }) async {
    await ApiService.getInstance().upsertStockItem(
      household,
      item,
      amount: amount,
      unit: unit,
    );
    await refresh();
  }

  Future<void> remove(Item item) async {
    await ApiService.getInstance().removeStockItem(household, item);
    await refresh();
  }

  bool isInStock(Item item) {
    if (state is! StockState) return false;
    return (state as StockState)
        .stockItems
        .any((s) => s.item.id == item.id);
  }
}

class StockState extends Equatable {
  final List<StockItem> stockItems;

  const StockState({this.stockItems = const []});

  @override
  List<Object?> get props => stockItems;
}

class LoadingStockState extends StockState {
  const LoadingStockState() : super(stockItems: const []);
}

class StockErrorState extends StockState {
  const StockErrorState() : super(stockItems: const []);
}
