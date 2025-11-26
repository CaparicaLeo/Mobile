import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p3/models/item_compra.dart';

class FirestoreService {
  final CollectionReference itemsCollection =
      FirebaseFirestore.instance.collection("items_compra");

  // Criar item
  Future<void> createItem(ItemCompra item) async {
    final map = item.toMap();

    // substitui dataAdicao para Timestamp do servidor
    map['dataAdicao'] = FieldValue.serverTimestamp();

    await itemsCollection.add(map);
  }

  // Ler itens (stream)
  Stream<List<ItemCompra>> readItems() {
    return itemsCollection.orderBy("dataAdicao", descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ItemCompra.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Atualizar
  Future<void> updateItem(ItemCompra item) async {
    if (item.id == null) return;
    await itemsCollection.doc(item.id).update(item.toMap());
  }

  // Deletar
  Future<void> deleteItem(String id) async {
    await itemsCollection.doc(id).delete();
  }
}
