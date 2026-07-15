import 'package:cloud_firestore/cloud_firestore.dart';

class ClientModel {
  final String id;
  final String name;
  final String address;

  const ClientModel({
    required this.id,
    required this.name,
    required this.address,
  });

  factory ClientModel.fromMap(String id, Map<String, dynamic> map) {
    return ClientModel(
      id: id,
      name: map['name'] as String? ?? '',
      address: map['address'] as String? ?? '',
    );
  }

  factory ClientModel.fromDoc(DocumentSnapshot doc) {
    return ClientModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'address': address,
  };

  ClientModel copyWith({String? name, String? address}) {
    return ClientModel(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ClientModel && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}
