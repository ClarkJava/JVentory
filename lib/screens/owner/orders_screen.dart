import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/status_badge.dart';

class OwnerOrdersScreen extends StatefulWidget {
  const OwnerOrdersScreen({super.key});

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  final OrderService _orderSvc = OrderService();
  String _statusFilter = 'All';
  String _search = '';
  final _searchCtrl = TextEditingController();

  final List<String> _filters = [
    'All',
    'processing',
    'in_transit',
    'delivered',
    'failed',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Order History'), centerTitle: true),
      body: StreamBuilder<List<OrderModel>>(
        stream: _orderSvc.getOrders(),
        builder: (context, snap) {
          final allOrders = snap.data ?? [];
          return OrdersTab(
            orders: allOrders,
            statusFilter: _statusFilter,
            search: _search,
            searchCtrl: _searchCtrl,
            filters: _filters,
            onFilterChanged: (f) => setState(() => _statusFilter = f),
            onSearchChanged: (s) => setState(() => _search = s),
            onOrderTap: (o) => _showDetail(context, o),
            canEdit: true,
          );
        },
      ),
    );
  }

  void _showDetail(BuildContext context, OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OrderDetailSheet(
        order: order,
        canEdit: true,
        onStatusChange: (status) async {
          await _orderSvc.updateDeliveryStatus(order.id, status);
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
    );
  }
}



class OrdersTab extends StatelessWidget {
  final List<OrderModel> orders;
  final String statusFilter;
  final String search;
  final TextEditingController searchCtrl;
  final List<String> filters;
  final void Function(String) onFilterChanged;
  final void Function(String) onSearchChanged;
  final void Function(OrderModel) onOrderTap;
  final bool canEdit;

  const OrdersTab({
    super.key,
    required this.orders,
    required this.statusFilter,
    required this.search,
    required this.searchCtrl,
    required this.filters,
    required this.onFilterChanged,
    required this.onSearchChanged,
    required this.onOrderTap,
    required this.canEdit,
  });

  List<OrderModel> get _filtered {
    var list = orders;
    if (statusFilter != 'All') {
      list = list.where((o) {
        switch (statusFilter) {
          case 'processing':
            return o.deliveryStatus == DeliveryStatus.processing;
          case 'in_transit':
            return o.deliveryStatus == DeliveryStatus.inTransit;
          case 'delivered':
            return o.deliveryStatus == DeliveryStatus.delivered;
          case 'failed':
            return o.deliveryStatus == DeliveryStatus.failed;
          default:
            return true;
        }
      }).toList();
    }
    if (search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where(
            (o) =>
                o.id.toLowerCase().contains(q) ||
                o.clientName.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  String _filterLabel(String f) {
    switch (f) {
      case 'in_transit':
        return 'In Transit';
      case 'processing':
        return 'Processing';
      case 'delivered':
        return 'Delivered';
      case 'failed':
        return 'Failed';
      default:
        return 'All';
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filtered;

    return Column(
      children: [
        
        Container(
          color: AppTheme.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              TextField(
                controller: searchCtrl,
                decoration: const InputDecoration(
                  hintText: 'Search order # or client name...',
                  prefixIcon: Icon(Icons.search_rounded),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: onSearchChanged,
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((f) {
                    final selected = statusFilter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_filterLabel(f)),
                        selected: selected,
                        onSelected: (_) => onFilterChanged(f),
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        checkmarkColor: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        
        Expanded(
          child: visible.isEmpty
              ? const Center(
                  child: Text(
                    'No orders found',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (ctx, i) {
                    final o = visible[i];
                    return _OrderCard(order: o, onTap: () => onOrderTap(o));
                  },
                ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy · h:mm a').format(order.createdAt);
    final totalStr = '₱${NumberFormat('#,##0.00').format(order.total)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.borderRadius12,
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.borderRadius12,
        child: InkWell(
          borderRadius: AppTheme.borderRadius12,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppTheme.primary,
                      ),
                    ),
                    StatusBadge.delivery(order.deliveryStatus),
                  ],
                ),
                const SizedBox(height: 10),

                
                Text(
                  order.clientName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    StatusBadge.source(order.source),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),

                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Price',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      totalStr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



class OrderDetailSheet extends StatefulWidget {
  final OrderModel order;
  final bool canEdit;
  final Future<void> Function(DeliveryStatus) onStatusChange;

  const OrderDetailSheet({
    super.key,
    required this.order,
    required this.canEdit,
    required this.onStatusChange,
  });

  @override
  State<OrderDetailSheet> createState() => _OrderDetailSheetState();
}

class _OrderDetailSheetState extends State<OrderDetailSheet> {
  late DeliveryStatus _selectedStatus;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.deliveryStatus;
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final dateStr = DateFormat('MMMM d, yyyy — h:mm a').format(order.createdAt);

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.id,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              StatusBadge.source(order.source),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),

          
          const Text(
            'CLIENT',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.clientName,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          if (order.clientAddress.isNotEmpty)
            Text(
              order.clientAddress,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 16),

          
          const Text(
            'ITEMS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: AppTheme.borderRadius8,
              border: Border.all(color: AppTheme.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.all(12),
              itemCount: order.items.length,
              separatorBuilder: (context, index) => const Divider(height: 12),
              itemBuilder: (ctx, idx) {
                final item = order.items[idx];
                return Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: item.mode == 'bulk'
                            ? AppTheme.accent
                            : AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.productName} (${item.mode})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₱${NumberFormat('#,##0.00').format(item.subtotal)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${item.quantity} × ₱${item.unitPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.05),
              borderRadius: AppTheme.borderRadius8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order Total',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  '₱${NumberFormat('#,##0.00').format(order.total)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),

          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'NOTES',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              order.notes,
              style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
            ),
          ],

          const SizedBox(height: 16),

          
          const Text(
            'DELIVERY STATUS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          widget.canEdit
              ? DropdownButtonFormField<DeliveryStatus>(
                  initialValue: _selectedStatus,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  items: DeliveryStatus.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            OrderModel(
                              id: '',
                              clientName: '',
                              clientAddress: '',
                              source: OrderSource.manager,
                              notes: '',
                              items: [],
                              total: 0,
                              createdAt: DateTime.now(),
                              deliveryStatus: s,
                            ).statusLabel,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedStatus = v!),
                )
              : Row(children: [StatusBadge.delivery(order.deliveryStatus)]),
          const SizedBox(height: 20),

          
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ),
              if (widget.canEdit) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed:
                          _saving ||
                              _selectedStatus == widget.order.deliveryStatus
                          ? null
                          : () async {
                              setState(() => _saving = true);
                              await widget.onStatusChange(_selectedStatus);
                            },
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Update Status'),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
