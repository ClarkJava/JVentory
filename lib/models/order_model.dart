import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderSource { manager, warehouse }

enum DeliveryStatus { processing, inTransit, delivered, failed }

class OrderItem {
  final String productId;
  final String productName;
  final String mode; 
  final String unitLabel;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.mode,
    required this.unitLabel,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['product_id'] as String? ?? '',
      productName: map['product_name'] as String? ?? '',
      mode: map['mode'] as String? ?? 'piece',
      unitLabel: map['unit_label'] as String? ?? 'pc',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (map['unit_price'] as num?)?.toDouble() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'product_id': productId,
    'product_name': productName,
    'mode': mode,
    'unit_label': unitLabel,
    'quantity': quantity,
    'unit_price': unitPrice,
    'subtotal': subtotal,
  };
}

class OrderModel {
  final String id;
  final String clientName;
  final String clientAddress;
  final OrderSource source;
  final String notes;
  final List<OrderItem> items;
  final double total;
  final DateTime createdAt;
  final DeliveryStatus deliveryStatus;

  const OrderModel({
    required this.id,
    required this.clientName,
    required this.clientAddress,
    required this.source,
    required this.notes,
    required this.items,
    required this.total,
    required this.createdAt,
    required this.deliveryStatus,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = (map['items'] as List<dynamic>?) ?? [];
    return OrderModel(
      id: id,
      clientName: map['client_name'] as String? ?? '',
      clientAddress: map['client_address'] as String? ?? '',
      source: (map['source'] as String?) == 'warehouse'
          ? OrderSource.warehouse
          : OrderSource.manager,
      notes: map['notes'] as String? ?? '',
      items: rawItems
          .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      total: (map['total'] as num?)?.toDouble() ?? 0,
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deliveryStatus: _parseStatus(map['delivery_status'] as String?),
    );
  }

  factory OrderModel.fromDoc(DocumentSnapshot doc) {
    return OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toMap() => {
    'client_name': clientName,
    'client_address': clientAddress,
    'source': source.name,
    'notes': notes,
    'items': items.map((e) => e.toMap()).toList(),
    'total': total,
    'created_at': Timestamp.fromDate(createdAt),
    'delivery_status': _statusString(deliveryStatus),
  };

  OrderModel copyWith({DeliveryStatus? deliveryStatus}) {
    return OrderModel(
      id: id,
      clientName: clientName,
      clientAddress: clientAddress,
      source: source,
      notes: notes,
      items: items,
      total: total,
      createdAt: createdAt,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
    );
  }

  String get statusLabel {
    switch (deliveryStatus) {
      case DeliveryStatus.processing:
        return 'Processing';
      case DeliveryStatus.inTransit:
        return 'In Transit';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.failed:
        return 'Failed';
    }
  }

  String get sourceLabel =>
      source == OrderSource.manager ? 'Manager' : 'Warehouse';

  static DeliveryStatus _parseStatus(String? raw) {
    switch (raw) {
      case 'in_transit':
        return DeliveryStatus.inTransit;
      case 'delivered':
        return DeliveryStatus.delivered;
      case 'failed':
        return DeliveryStatus.failed;
      default:
        return DeliveryStatus.processing;
    }
  }

  static String _statusString(DeliveryStatus s) {
    switch (s) {
      case DeliveryStatus.processing:
        return 'processing';
      case DeliveryStatus.inTransit:
        return 'in_transit';
      case DeliveryStatus.delivered:
        return 'delivered';
      case DeliveryStatus.failed:
        return 'failed';
    }
  }
}
