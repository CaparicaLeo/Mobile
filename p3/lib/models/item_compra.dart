import 'package:cloud_firestore/cloud_firestore.dart';

class ItemCompra {
  String? id;
  String nome;
  int quantidade;
  double? preco;
  String categoria;
  String prioridade;
  DateTime? dataAdicao;
  String? observacao;
  bool comprado;

  ItemCompra({
    this.id,
    required this.nome,
    required this.quantidade,
    this.preco,
    required this.categoria,
    required this.prioridade,
    this.dataAdicao,
    this.observacao,
    this.comprado = false,
  });

  // Firestore -> ItemCompra
  factory ItemCompra.fromFirestore(
      Map<String, dynamic> data, String documentId) {
    
    final rawDate = data['dataAdicao'];

    DateTime? parsedDate;

    if (rawDate != null) {
      if (rawDate is Timestamp) {
        parsedDate = rawDate.toDate();
      } else if (rawDate is String) {
        parsedDate = DateTime.parse(rawDate);
      }
    }

    return ItemCompra(
      id: documentId,
      nome: data['nome'],
      quantidade: data['quantidade'],
      preco: (data['preco'] as num?)?.toDouble(),
      categoria: data['categoria'],
      prioridade: data['prioridade'],
      dataAdicao: parsedDate,
      observacao: data['observacao'],
      comprado: data['comprado'] ?? false,
    );
  }

  // ItemCompra -> Firestore
  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'quantidade': quantidade,
      'preco': preco,
      'categoria': categoria,
      'prioridade': prioridade,
      'dataAdicao': dataAdicao?.toIso8601String(),
      'observacao': observacao,
      'comprado': comprado,
    };
  }
}
