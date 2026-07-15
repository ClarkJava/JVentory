import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('products');

  
  Stream<List<ProductModel>> getProducts() {
    return _col.orderBy('name').snapshots().map(
      (snap) => snap.docs
          .map((d) => ProductModel.fromDoc(d))
          .toList(),
    );
  }

  
  Future<void> addProduct(ProductModel product) async {
    await _col.add(product.toMap());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _col.doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _col.doc(id).delete();
  }

  
  
  
  Future<void> adjustStock(String productId, int delta) async {
    await _col.doc(productId).update({
      'pieces_on_hand': FieldValue.increment(delta),
    });
  }

  
  Future<void> incrementReserved(String productId, int quantity) async {
    await _col.doc(productId).update({
      'reserved': FieldValue.increment(quantity),
    });
  }

  
  Future<void> decrementReserved(String productId, int quantity) async {
    await _col.doc(productId).update({
      'reserved': FieldValue.increment(-quantity),
    });
  }
}
