import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'adjust_stock_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final ProductService _svc = ProductService();
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _categoryFilter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Inventory Levels'),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search_rounded),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['All', 'Food', 'Beverage'].map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(f),
                        selected: _categoryFilter == f,
                        onSelected: (_) => setState(() => _categoryFilter = f),
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: _categoryFilter == f ? Colors.white : AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        checkmarkColor: Colors.white,
                      ),
                    ),
                  ).toList(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          
          Expanded(
            child: StreamBuilder<List<ProductModel>>(
              stream: _svc.getProducts(),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var products = snap.data ?? [];

                if (_search.isNotEmpty) {
                  final q = _search.toLowerCase();
                  products = products
                      .where((p) => p.name.toLowerCase().contains(q))
                      .toList();
                }
                if (_categoryFilter == 'Food') {
                  products = products.where((p) => p.category == ProductCategory.food).toList();
                } else if (_categoryFilter == 'Beverage') {
                  products = products.where((p) => p.category == ProductCategory.beverage).toList();
                }

                if (products.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 48, color: AppTheme.textDisabled),
                        SizedBox(height: 12),
                        Text('No products found', style: TextStyle(color: AppTheme.textSecondary)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: products.length,
                  itemBuilder: (ctx, i) {
                    final p = products[i];
                    return _InventoryCard(
                      product: p,
                      onAdjust: () => _showAdjust(context, p),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAdjust(BuildContext context, ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdjustStockSheet(product: product, svc: _svc),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onAdjust;

  const _InventoryCard({required this.product, required this.onAdjust});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.borderRadius12,
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: product.category == ProductCategory.food ? AppTheme.successLight : AppTheme.infoLight,
                        borderRadius: AppTheme.borderRadius4,
                      ),
                      child: Text(
                        product.categoryLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: product.category == ProductCategory.food ? AppTheme.success : AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Unit: ${product.piecesPerUnit} pcs/${product.bulkUnitLabel}',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                    const Spacer(),
                    StatusBadge.stock(product.stockStatus),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCell(
                  label: 'On Hand',
                  value: fmt.format(product.piecesOnHand),
                  color: AppTheme.textPrimary,
                ),
                _StatCell(
                  label: 'Reserved',
                  value: fmt.format(product.reserved),
                  color: product.reserved > 0 ? AppTheme.warning : AppTheme.textSecondary,
                ),
                _StatCell(
                  label: 'Available',
                  value: fmt.format(product.available),
                  color: product.available <= 0 ? AppTheme.error : AppTheme.success,
                  bold: true,
                ),
              ],
            ),
          ),

          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.surfaceVariant,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '≈ Unit Equivalent: ${product.unitEquiv} ${product.bulkUnitLabel}s',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                ),
                Text(
                  'Reorder Level: ${fmt.format(product.reorderLevel)} pcs',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton.icon(
              onPressed: onAdjust,
              icon: const Icon(Icons.tune_rounded, size: 16),
              label: const Text('Adjust Stock Levels'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(11),
                    bottomRight: Radius.circular(11),
                  ),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;

  const _StatCell({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
