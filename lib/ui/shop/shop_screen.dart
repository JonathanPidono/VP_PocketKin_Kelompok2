import 'package:flutter/material.dart';
import '../../domain/models/item.dart';
import '../../domain/results/action_result.dart';
import 'shop_view_model.dart';
import 'widgets/catalog_item_tile.dart';
import 'widgets/inventory_section.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.viewModel,
  });

  final ShopViewModel viewModel;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadCatalog();
    });
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleBuy(Item item) async {
    final result = await widget.viewModel.buyItem(item);
    if (!mounted || result == null) return;
    if (result case ActionRejected(:final message)) {
      _showSnackBar(message);
    }
  }

  Future<void> _handleSell(String itemId) async {
    final result = await widget.viewModel.sellItem(itemId);
    if (!mounted) return;
    if (result case ActionRejected(:final message)) {
      _showSnackBar(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (vm.isMarketDayActive) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.local_offer, color: Colors.green.shade700),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Market Day (Hari 3)! Semua harga diskon 20%.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              'Katalog Toko',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            _buildCatalogSection(vm),
            const SizedBox(height: 20),
            InventorySection(
              entries: vm.inventoryEntries,
              totalCount: vm.inventoryCount,
              maxCapacity: vm.maxInventoryCapacity,
              sellPriceOf: vm.sellPriceOf,
              onSell: _handleSell,
            ),
          ],
        );
      },
    );
  }

  Widget _buildCatalogSection(ShopViewModel vm) {
    if (vm.isLoadingCatalog) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.catalogError != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                vm.catalogError!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => vm.loadCatalog(force: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.catalog.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Katalog belum tersedia.', textAlign: TextAlign.center),
        ),
      );
    }

    return Column(
      children: vm.catalog.map((item) {
        return CatalogItemTile(
          item: item,
          unitPrice: vm.displayPriceOf(item),
          quantity: vm.selectedQuantityFor(item.id),
          minQuantity: vm.minBuyQuantity,
          maxQuantity: vm.maxBuyQuantity,
          isAnyPurchasing: vm.isPurchasing,
          isThisItemPurchasing: vm.purchasingItemId == item.id,
          onDecrement: () => vm.decrementQuantity(item.id),
          onIncrement: () => vm.incrementQuantity(item.id),
          onBuy: () => _handleBuy(item),
        );
      }).toList(),
    );
  }
}