import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../widgets/app_theme.dart';
import '../owner/orders_screen.dart' show OrdersTab, OrderDetailSheet;

class WarehouseOrdersScreen extends StatefulWidget {
  const WarehouseOrdersScreen({super.key});

  @override
  State<WarehouseOrdersScreen> createState() => _WarehouseOrdersScreenState();
}

class _WarehouseOrdersScreenState extends State<WarehouseOrdersScreen> {
  final OrderService _orderSvc = OrderService();
  String _statusFilter = 'All';
  String _search = '';
  final _searchCtrl = TextEditingController();

  final List<String> _filters = [
    'All',
    'processing',
    'in_transit',
    'delivered',
    'failed'
  ];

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
        title: const Text('Order Tracking'),
        centerTitle: true,
      ),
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
            canEdit: false, 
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
        canEdit: false,
        onStatusChange: (_) async {},
      ),
    );
  }
}
