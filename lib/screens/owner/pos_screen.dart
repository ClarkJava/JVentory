import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/client_model.dart';
import '../../models/product_model.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/client_service.dart';
import '../../services/product_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/product_card.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  ClientModel? _selectedClient;
  final List<_LineItem> _lineItems = [];
  final _notesCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  String _categoryFilter = 'All';
  bool _placing = false;
  String? _successMsg;

  final ClientService _clientSvc = ClientService();
  final ProductService _productSvc = ProductService();
  final OrderService _orderSvc = OrderService();

  @override
  void dispose() {
    _notesCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  double get _total =>
      _lineItems.fold(0, (sum, item) => sum + item.subtotal);

  void _addItem(ProductModel product, int qty, String mode) {
    setState(() {
      final idx = _lineItems.indexWhere(
        (i) => i.product.id == product.id && i.mode == mode,
      );
      if (idx >= 0) {
        final existing = _lineItems[idx];
        _lineItems[idx] = existing.copyWith(
          quantity: existing.quantity + qty,
        );
      } else {
        _lineItems.add(_LineItem(product: product, quantity: qty, mode: mode));
      }
      _successMsg = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${product.name} to order summary'),
        duration: const Duration(seconds: 1),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppTheme.accentLight,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            setState(() {
              final idx = _lineItems.indexWhere(
                (i) => i.product.id == product.id && i.mode == mode,
              );
              if (idx >= 0) {
                final existing = _lineItems[idx];
                if (existing.quantity > qty) {
                  _lineItems[idx] = existing.copyWith(quantity: existing.quantity - qty);
                } else {
                  _lineItems.removeAt(idx);
                }
              }
            });
          },
        ),
      ),
    );
  }

  void _removeItem(int idx) => setState(() => _lineItems.removeAt(idx));

  void _changeQty(int idx, int newQty) {
    if (newQty < 1) return;
    setState(() => _lineItems[idx] = _lineItems[idx].copyWith(quantity: newQty));
  }

  Future<void> _placeOrder() async {
    if (_selectedClient == null || _lineItems.isEmpty) return;
    setState(() {
      _placing = true;
      _successMsg = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      final now = DateTime.now();
      final items = _lineItems
          .map((li) => OrderItem(
                productId: li.product.id,
                productName: li.product.name,
                mode: li.mode,
                unitLabel: li.mode == 'bulk'
                    ? li.product.bulkUnitLabel
                    : 'pc',
                quantity: li.quantity,
                unitPrice: li.mode == 'bulk'
                    ? li.product.bulkPrice
                    : li.product.piecePrice,
                subtotal: li.subtotal,
              ))
          .toList();

      final order = OrderModel(
        id: '',
        clientName: _selectedClient!.name,
        clientAddress: _selectedClient!.address,
        source: auth.isOwner ? OrderSource.manager : OrderSource.warehouse,
        notes: _notesCtrl.text.trim(),
        items: items,
        total: _total,
        createdAt: now,
        deliveryStatus: DeliveryStatus.processing,
      );

      final allProducts = await _productSvc.getProducts().first;

      final orderId = await _orderSvc.placeOrder(
        order: order,
        products: allProducts,
      );

      if (mounted) {
        setState(() {
          _lineItems.clear();
          _selectedClient = null;
          _notesCtrl.clear();
          _successMsg = 'Order $orderId placed successfully!';
          _placing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _placing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Point of Sale'),
          centerTitle: true,
          bottom: TabBar(
            tabs: [
              const Tab(
                icon: Icon(Icons.grid_view_rounded, size: 20),
                text: 'Product Browser',
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shopping_cart_rounded, size: 20),
                    const SizedBox(width: 8),
                    const Text('Order Summary'),
                    if (_lineItems.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          '${_lineItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            
            Column(
              children: [
                
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  color: AppTheme.surface,
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Search products...',
                          prefixIcon: Icon(Icons.search_rounded),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: ['All', 'Food', 'Beverage']
                            .map(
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
                                  ),
                                  checkmarkColor: Colors.white,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                
                Expanded(
                  child: StreamBuilder<List<ProductModel>>(
                    stream: _productSvc.getProducts(),
                    builder: (ctx, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      var products = snap.data ?? [];
                      
                      final q = _searchCtrl.text.toLowerCase();
                      if (q.isNotEmpty) {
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
                          child: Text(
                            'No products found',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.9,
                        ),
                        itemCount: products.length,
                        itemBuilder: (ctx, i) => ProductCard(
                          product: products[i],
                          onAdd: _addItem,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            
            Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      
                      if (_successMsg != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.successLight,
                            borderRadius: AppTheme.borderRadius8,
                            border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _successMsg!,
                                  style: const TextStyle(
                                    color: AppTheme.success,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      
                      const _SectionLabel(label: 'Client'),
                      const SizedBox(height: 8),
                      StreamBuilder<List<ClientModel>>(
                        stream: _clientSvc.getClients(),
                        builder: (ctx, snap) {
                          final clients = snap.data ?? [];
                          return DropdownButtonFormField<ClientModel>(
                            initialValue: _selectedClient,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Select a client...',
                              prefixIcon: Icon(Icons.business_rounded),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            items: clients
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c.name),
                                    ))
                                .toList(),
                            onChanged: (c) => setState(() => _selectedClient = c),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      
                      const _SectionLabel(label: 'Order Items'),
                      const SizedBox(height: 8),
                      if (_lineItems.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: AppTheme.borderRadius12,
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.shopping_cart_outlined, size: 36, color: AppTheme.textDisabled),
                              SizedBox(height: 8),
                              Text(
                                'Your cart is empty',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Browse products and tap Add',
                                style: TextStyle(
                                  color: AppTheme.textDisabled,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...List.generate(
                          _lineItems.length,
                          (i) => _LineItemRow(
                            item: _lineItems[i],
                            onRemove: () => _removeItem(i),
                            onQtyChange: (q) => _changeQty(i, q),
                          ),
                        ),
                      const SizedBox(height: 20),

                      
                      const _SectionLabel(label: 'Optional Notes'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Add notes for delivery/processing...',
                        ),
                      ),
                    ],
                  ),
                ),

                
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: const Border(top: BorderSide(color: AppTheme.border)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              '₱${NumberFormat('#,##0.00').format(_total)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: (_selectedClient == null || _lineItems.isEmpty || _placing)
                                ? null
                                : _placeOrder,
                            icon: _placing
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 18),
                            label: Text(_placing ? 'Placing Order...' : 'Place Order'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _LineItem {
  final ProductModel product;
  final int quantity;
  final String mode;

  const _LineItem({
    required this.product,
    required this.quantity,
    required this.mode,
  });

  double get unitPrice =>
      mode == 'bulk' ? product.bulkPrice : product.piecePrice;

  double get subtotal => unitPrice * quantity;

  String get unitLabel =>
      mode == 'bulk' ? product.bulkUnitLabel : 'pc';

  _LineItem copyWith({int? quantity}) {
    return _LineItem(
      product: product,
      quantity: quantity ?? this.quantity,
      mode: mode,
    );
  }
}

class _LineItemRow extends StatelessWidget {
  final _LineItem item;
  final VoidCallback onRemove;
  final void Function(int qty) onQtyChange;

  const _LineItemRow({
    required this.item,
    required this.onRemove,
    required this.onQtyChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.borderRadius8,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: item.mode == 'bulk' ? AppTheme.accent : AppTheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.mode == "bulk" ? "Bulk" : "Piece"} · ₱${item.unitPrice.toStringAsFixed(2)}/${item.unitLabel}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          Row(
            children: [
              _SmallQtyBtn(
                icon: Icons.remove,
                onTap: () => onQtyChange(item.quantity - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${item.quantity}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              _SmallQtyBtn(
                icon: Icons.add,
                onTap: () => onQtyChange(item.quantity + 1),
              ),
            ],
          ),
          const SizedBox(width: 12),
          
          SizedBox(
            width: 64,
            child: Text(
              '₱${NumberFormat('#,##0').format(item.subtotal)}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppTheme.primary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 12),
          
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallQtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallQtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32, 
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.border),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 14, color: AppTheme.textPrimary),
      ),
    );
  }
}
