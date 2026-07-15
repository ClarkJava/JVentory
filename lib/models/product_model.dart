import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductCategory { food, beverage }

enum BulkUnit { kase, sack, bag, box }

enum StockStatus { ok, low, overAllocated }

class ProductModel {
  final String id;
  final String name;
  final ProductCategory category;
  final BulkUnit bulkUnit;
  final int piecesPerUnit;
  final double bulkPrice;
  final double piecePrice;
  final int piecesOnHand;
  final int reserved;
  final int reorderLevel;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.bulkUnit,
    required this.piecesPerUnit,
    required this.bulkPrice,
    required this.piecePrice,
    required this.piecesOnHand,
    required this.reserved,
    required this.reorderLevel,
  });

  
  int get available => piecesOnHand - reserved;
  int get unitEquiv => piecesPerUnit > 0 ? (available / piecesPerUnit).floor() : 0;

  StockStatus get stockStatus {
    if (available <= 0) return StockStatus.overAllocated;
    if (piecesOnHand <= reorderLevel) return StockStatus.low;
    return StockStatus.ok;
  }

  
  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: map['name'] as String? ?? '',
      category: (map['category'] as String?) == 'beverage'
          ? ProductCategory.beverage
          : ProductCategory.food,
      bulkUnit: _parseBulkUnit(map['bulk_unit'] as String?),
      piecesPerUnit: (map['pieces_per_unit'] as num?)?.toInt() ?? 1,
      bulkPrice: (map['bulk_price'] as num?)?.toDouble() ?? 0,
      piecePrice: (map['piece_price'] as num?)?.toDouble() ?? 0,
      piecesOnHand: (map['pieces_on_hand'] as num?)?.toInt() ?? 0,
      reserved: (map['reserved'] as num?)?.toInt() ?? 0,
      reorderLevel: (map['reorder_level'] as num?)?.toInt() ?? 0,
    );
  }

  factory ProductModel.fromDoc(DocumentSnapshot doc) {
    return ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category.name,
    'bulk_unit': _bulkUnitString(bulkUnit),
    'pieces_per_unit': piecesPerUnit,
    'bulk_price': bulkPrice,
    'piece_price': piecePrice,
    'pieces_on_hand': piecesOnHand,
    'reserved': reserved,
    'reorder_level': reorderLevel,
  };

  ProductModel copyWith({
    String? id,
    String? name,
    ProductCategory? category,
    BulkUnit? bulkUnit,
    int? piecesPerUnit,
    double? bulkPrice,
    double? piecePrice,
    int? piecesOnHand,
    int? reserved,
    int? reorderLevel,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      bulkUnit: bulkUnit ?? this.bulkUnit,
      piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
      bulkPrice: bulkPrice ?? this.bulkPrice,
      piecePrice: piecePrice ?? this.piecePrice,
      piecesOnHand: piecesOnHand ?? this.piecesOnHand,
      reserved: reserved ?? this.reserved,
      reorderLevel: reorderLevel ?? this.reorderLevel,
    );
  }

  String get categoryLabel =>
      category == ProductCategory.food ? 'Food' : 'Beverage';

  String get bulkUnitLabel => _bulkUnitString(bulkUnit);

  static BulkUnit _parseBulkUnit(String? raw) {
    switch (raw) {
      case 'sack':
        return BulkUnit.sack;
      case 'bag':
        return BulkUnit.bag;
      case 'box':
        return BulkUnit.box;
      default:
        return BulkUnit.kase;
    }
  }

  static String _bulkUnitString(BulkUnit u) {
    switch (u) {
      case BulkUnit.kase:
        return 'case';
      case BulkUnit.sack:
        return 'sack';
      case BulkUnit.bag:
        return 'bag';
      case BulkUnit.box:
        return 'box';
    }
  }
}
