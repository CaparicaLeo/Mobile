import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

String idColumn = "idColumn";
String nomeColumn = "nomeColumn";
String quantidadeColumn = "quantidadeColumn";
String precoColumn = "precoColumn";
String categoriaColumn = "categoriaColumn";
String prioridadeColumn = "prioridadeColumn";
String dataAdicaoColumn = "dataAdicaoColumn";
String observacaoColumn = "observacaoColumn";
String compradoColumn = "compradoColumn";
String itemTable = "itemCompraTable";

class ItemCompraHelper {
  static final ItemCompraHelper _instance = ItemCompraHelper._internal();

  factory ItemCompraHelper() => _instance;

  ItemCompraHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    } else {
      _db = await inicializarDB();
      return _db!;
    }
  }

  Future<Database> inicializarDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, "itemcompranew.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int newVersion) async {
        await db.execute(
          "CREATE TABLE itemCompraTable ("
          "$idColumn INTEGER PRIMARY KEY AUTOINCREMENT, "
          "$nomeColumn TEXT NOT NULL, "
          "$quantidadeColumn INTEGER NOT NULL, "
          "$precoColumn REAL, "
          "$categoriaColumn TEXT NOT NULL, "
          "$prioridadeColumn TEXT NOT NULL, "
          "$dataAdicaoColumn TEXT, "
          "$observacaoColumn TEXT, "
          "$compradoColumn INTEGER)",
        );
      },
    );
  }

  Future<ItemCompra> saveItemCompra(ItemCompra item) async {
    Database dbItem = await db;
    item.id = await dbItem.insert(itemTable, item.toMap());
    return item;
  }

  Future<ItemCompra> updateItemCompra(ItemCompra item) async {
    Database dbItem = await db;
    await dbItem.update(
      itemTable,
      item.toMap(),
      where: "$idColumn = ?",
      whereArgs: [item.id],
    );
    return item;
  }

  Future<ItemCompra?> getItemCompra(int id) async {
    Database dbItem = await db;
    List<Map> maps = await dbItem.query(
      itemTable,
      columns: [
        idColumn,
        nomeColumn,
        quantidadeColumn,
        precoColumn,
        categoriaColumn,
        prioridadeColumn,
        dataAdicaoColumn,
        observacaoColumn,
        compradoColumn,
      ],
      where: "$idColumn = ?",
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ItemCompra.fromMap(maps.first as Map<String, dynamic>);
    } else {
      return null;
    }
  }

  Future<List<ItemCompra>> getAllItemsCompra() async {
    Database dbItem = await db;
    List<Map<String, dynamic>> maps = await dbItem.query(itemTable);
    List<ItemCompra> items = [];
    for (Map<String, dynamic> m in maps) {
      items.add(ItemCompra.fromMap(m));
    }
    return items;
  }

  Future<int> deleteItemCompra(int id) async {
    Database dbItem = await db;
    return await dbItem.delete(
      itemTable,
      where: "$idColumn = ?",
      whereArgs: [id],
    );
  }
}

class ItemCompra {
  int? id;
  String nome;
  int quantidade;
  double? preco;
  String categoria;
  String prioridade;
  DateTime? dataAdicao;
  String? observacao;
  bool? comprado;

  ItemCompra({
    this.id,
    required this.nome,
    required this.quantidade,
    this.preco,
    required this.categoria,
    required this.prioridade,
    this.dataAdicao,
    this.observacao,
    this.comprado,
  });

  ItemCompra.fromMap(Map<String, dynamic> map)
    : id = map[idColumn],
      nome = map[nomeColumn],
      quantidade = map[quantidadeColumn],
      preco = map[precoColumn],
      categoria = map[categoriaColumn],
      prioridade = map[prioridadeColumn],
      dataAdicao = map[dataAdicaoColumn] != null
          ? DateTime.parse(map[dataAdicaoColumn])
          : null,
      observacao = map[observacaoColumn],
      comprado = map[compradoColumn] == 1 ? true : false;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      nomeColumn: nome,
      quantidadeColumn: quantidade,
      precoColumn: preco,
      categoriaColumn: categoria,
      prioridadeColumn: prioridade,
      dataAdicaoColumn: dataAdicao?.toIso8601String(),
      observacaoColumn: observacao,
      compradoColumn: comprado == true ? 1 : 0,
    };
    if (id != null) {
      map[idColumn] = id;
    }
    return map;
  }

  @override
  String toString() {
    return "ItemCompra(id: $id, nome: $nome, quantidade: $quantidade, preco: $preco, categoria: $categoria, prioridade: $prioridade, dataAdicao: $dataAdicao, observacao: $observacao, comprado: $comprado)";
  }
}
