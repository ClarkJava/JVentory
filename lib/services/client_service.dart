import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_model.dart';

class ClientService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('clients');

  Stream<List<ClientModel>> getClients() {
    return _col.orderBy('name').snapshots().map(
      (snap) => snap.docs.map((d) => ClientModel.fromDoc(d)).toList(),
    );
  }

  Future<void> addClient(ClientModel client) async {
    await _col.add(client.toMap());
  }

  Future<void> updateClient(ClientModel client) async {
    await _col.doc(client.id).update(client.toMap());
  }

  Future<void> deleteClient(String id) async {
    await _col.doc(id).delete();
  }
}
