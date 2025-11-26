import 'package:flutter/material.dart';
import 'package:p2/helpers/item_compra_helper.dart';
import 'package:p2/views/item_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ItemCompraHelper helper = ItemCompraHelper();
  List<ItemCompra> items = [];

  @override
  void initState() {
    super.initState();
    _loadAllItems();
  }

  void _loadAllItems() async {
    final list = await helper.getAllItemsCompra();
    setState(() => items = list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),

      appBar: AppBar(
        backgroundColor: Colors.green,
        centerTitle: true,
        elevation: 1,
        title: const Text(
          "Lista de Compras",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        onPressed: () => _showItemCompraPage(),
        label: const Text("Adicionar Item"),
        icon: const Icon(Icons.add),
      ),

      body: items.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _buildItemTile(items[i]),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              "Nenhum item ainda",
              style: TextStyle(fontSize: 17, color: Colors.grey.shade700),
            ),
            Text(
              "Clique em “Adicionar Item” para criar",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemTile(ItemCompra item) {
    return GestureDetector(
      onTap: () => _showItemCompraPage(itemCompra: item),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

          leading: Container(
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.shopping_basket, color: Colors.green),
          ),

          title: Text(
            item.nome,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Quantidade: ${item.quantidade}"),
              Text("Categoria: ${item.categoria}"),
              Text("Prioridade: ${item.prioridade}"),
              Text(
                item.comprado == true ? "Status: Comprado" : "Status: Pendente",
                style: TextStyle(
                  color: item.comprado == true ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            color: Colors.red,
            onPressed: () => _confirmDelete(item),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(ItemCompra item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Excluir Item"),
        content: Text("Tem certeza que deseja excluir '${item.nome}'?"),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Excluir", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              await helper.deleteItemCompra(item.id!);
              _loadAllItems();
            },
          ),
        ],
      ),
    );
  }

  void _showItemCompraPage({ItemCompra? itemCompra}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ItemPage(itemCompra: itemCompra)),
    );

    if (result != null) _loadAllItems();
  }
}
