import 'package:equatable/equatable.dart';
import 'package:kitchenowl/models/item.dart';

class StockItem extends Equatable {
  final int householdId;
  final Item item;
  final double? amount;
  final String? unit;

  const StockItem({
    required this.householdId,
    required this.item,
    this.amount,
    this.unit,
  });

  factory StockItem.fromJson(Map<String, dynamic> map) => StockItem(
        householdId: map['household_id'] as int,
        item: Item.fromJson(map['item'] as Map<String, dynamic>),
        amount: (map['amount'] as num?)?.toDouble(),
        unit: map['unit'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'household_id': householdId,
        if (amount != null) 'amount': amount,
        if (unit != null) 'unit': unit,
      };

  @override
  List<Object?> get props => [householdId, item, amount, unit];
}
