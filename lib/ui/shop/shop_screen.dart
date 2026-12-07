import 'package:flutter/material.dart';
import '../../domain/models/item.dart';
import '../../domain/results/action_result.dart';
import 'shop_view_model.dart';
import 'widgets/catalog_item_tile.dart';
import 'widgets/inventory_section.dart';

/// UI-03: Layar Toko & Tas (body tab di dalam AppShell, tanpa Scaffold sendiri).
/// Hanya mengenal 1 ViewModel (ShopViewModel) sesuai NFR-ARS-02.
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
    // FR-TKO-01: muat katalog dari ShopService saat ShopScreen pertama dibuka.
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
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (vm.isMarketDayActive) ...[
              const _MarketDayBanner(),
              const SizedBox(height: 16),
            ],
            Text(
              'Katalog Toko',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            _buildCatalogSection(context, vm),
            const SizedBox(height: 12),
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

  Widget _buildCatalogSection(BuildContext context, ShopViewModel vm) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (vm.isLoadingCatalog) {
      return Card(
        elevation: 0,
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                'Memuat katalog toko...',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.catalogError != null) {
      return Card(
        elevation: 0,
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off,
                  color: Colors.red.shade800,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                vm.catalogError!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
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
      return Card(
        elevation: 0,
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Katalog belum tersedia.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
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

class _MarketDayBanner extends StatelessWidget {
  const _MarketDayBanner();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.local_offer, color: Colors.orange.shade800),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Market Day (Hari 3)',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Semua harga item diskon 20% selama Jam 48–71.',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.shade800,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '-20%',
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}