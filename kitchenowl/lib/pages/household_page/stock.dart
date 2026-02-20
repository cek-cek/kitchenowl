import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kitchenowl/app.dart';
import 'package:kitchenowl/cubits/stock_cubit.dart';
import 'package:kitchenowl/kitchenowl.dart';
import 'package:kitchenowl/models/item.dart';
import 'package:kitchenowl/models/stock_item.dart';
import 'package:kitchenowl/services/api/api_service.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<StockCubit>(context);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: BlocBuilder<StockCubit, StockState>(
          bloc: cubit,
          builder: (context, state) {
            if (state is LoadingStockState) {
              return CustomScrollView(
                primary: true,
                slivers: [
                  _buildHeader(context, cubit),
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }

            if (state is StockErrorState) {
              return CustomScrollView(
                primary: true,
                slivers: [
                  _buildHeader(context, cubit),
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)!.error,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ],
              );
            }

            if (state.stockItems.isEmpty) {
              return CustomScrollView(
                primary: true,
                slivers: [
                  _buildHeader(context, cubit),
                  SliverFillRemaining(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)!.stockEmpty,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return CustomScrollView(
              primary: true,
              slivers: [
                _buildHeader(context, cubit),
                SliverList.builder(
                  itemCount: state.stockItems.length,
                  itemBuilder: (context, index) {
                    final stockItem = state.stockItems[index];
                    return _StockItemTile(
                      stockItem: stockItem,
                      onRemove: () => cubit.remove(stockItem.item),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  SliverPadding _buildHeader(BuildContext context, StockCubit cubit) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(
        child: Container(
          height: 80,
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.stock,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (!App.isOffline)
                IconButton(
                  tooltip: AppLocalizations.of(context)!.addToStock,
                  onPressed: () => _showAddItemDialog(context, cubit),
                  icon: const Icon(Icons.add_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddItemDialog(
    BuildContext context,
    StockCubit cubit,
  ) async {
    final result = await showSearch<Item?>(
      context: context,
      delegate: _ItemSearchDelegate(cubit),
    );
    if (result != null) {
      await cubit.addOrUpdate(result);
    }
  }
}

class _StockItemTile extends StatelessWidget {
  final StockItem stockItem;
  final VoidCallback onRemove;

  const _StockItemTile({
    required this.stockItem,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    String? subtitle;
    if (stockItem.amount != null) {
      subtitle = stockItem.amount.toString();
      if (stockItem.unit != null && stockItem.unit!.isNotEmpty) {
        subtitle = '$subtitle ${stockItem.unit}';
      }
    }

    return ListTile(
      leading: stockItem.item.icon != null
          ? Text(
              stockItem.item.icon!,
              style: const TextStyle(fontSize: 24),
            )
          : const Icon(Icons.inventory_2_outlined),
      title: Text(stockItem.item.name),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: IconButton(
        tooltip: AppLocalizations.of(context)!.removeFromStock,
        icon: const Icon(Icons.remove_circle_outline_rounded),
        onPressed: onRemove,
      ),
    );
  }
}

class _ItemSearchDelegate extends SearchDelegate<Item?> {
  final StockCubit cubit;

  _ItemSearchDelegate(this.cubit);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSuggestionList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSuggestionList(context);
  }

  Widget _buildSuggestionList(BuildContext context) {
    return FutureBuilder<List<Item>?>(
      future: _searchItems(context),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? [];
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              leading: item.icon != null
                  ? Text(
                      item.icon!,
                      style: const TextStyle(fontSize: 24),
                    )
                  : const Icon(Icons.inventory_2_outlined),
              title: Text(item.name),
              onTap: () => close(context, item),
            );
          },
        );
      },
    );
  }

  Future<List<Item>?> _searchItems(BuildContext context) async {
    if (query.isEmpty) return const [];
    final results =
        await ApiService.getInstance().searchItem(cubit.household, query);
    return results?.cast<Item>();
  }
}
