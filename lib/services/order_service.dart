import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference get _ordersCol => _db.collection('orders');
  DocumentReference get _counterDoc => _db.collection('counters').doc('orders');

  
  Stream<List<OrderModel>> getOrders() {
    return _ordersCol
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => OrderModel.fromDoc(d)).toList());
  }

  
  
  
  
  
  Future<String> placeOrder({
    required OrderModel order,
    required List<ProductModel> products, 
  }) async {
    final year = DateFormat('yyyy').format(order.createdAt);
    final counterKey = '${year}_count';

    String orderId = '';

    await _db.runTransaction((tx) async {
      
      final counterSnap = await tx.get(_counterDoc);
      int currentCount = 0;
      if (counterSnap.exists) {
        currentCount = (counterSnap.data() as Map<String, dynamic>?)?[counterKey] as int? ?? 0;
      }
      final nextCount = currentCount + 1;
      final paddedNum = nextCount.toString().padLeft(3, '0');
      orderId = 'ORD-$year-$paddedNum';

      if (counterSnap.exists) {
        tx.update(_counterDoc, {counterKey: nextCount});
      } else {
        tx.set(_counterDoc, {counterKey: nextCount});
      }

      
      final orderRef = _ordersCol.doc(orderId);
      final orderData = order.toMap();
      orderData['id'] = orderId;
      tx.set(orderRef, orderData);

      
      for (final item in order.items) {
        final productRef = _db.collection('products').doc(item.productId);
        int reserveQty;
        if (item.mode == 'bulk') {
          
          final prod = products.where((p) => p.id == item.productId).firstOrNull;
          reserveQty = item.quantity * (prod?.piecesPerUnit ?? 1);
        } else {
          reserveQty = item.quantity;
        }
        tx.update(productRef, {'reserved': FieldValue.increment(reserveQty)});
      }
    });

    return orderId;
  }

  
  Future<void> updateDeliveryStatus(String orderId, DeliveryStatus status) async {
    String statusStr;
    switch (status) {
      case DeliveryStatus.processing:
        statusStr = 'processing';
        break;
      case DeliveryStatus.inTransit:
        statusStr = 'in_transit';
        break;
      case DeliveryStatus.delivered:
        statusStr = 'delivered';
        break;
      case DeliveryStatus.failed:
        statusStr = 'failed';
        break;
    }
    await _ordersCol.doc(orderId).update({'delivery_status': statusStr});
  }
}
