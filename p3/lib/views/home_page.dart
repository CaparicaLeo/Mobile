import 'package:flutter/material.dart';
import 'package:p3/models/item_compra.dart';
import 'package:p3/services/auth_service.dart';
import 'package:p3/views/item_page.dart';
import 'package:p3/services/firestore_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService firestore = FirestoreService();
  final AuthService auth = AuthService();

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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white,),
            tooltip: "Sair",
            onPressed: () async {
              await auth.logout();
            },
          )
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ItemPage()),
          );
        },
        label: const Text("Adicionar Item"),
        icon: const Icon(Icons.add),
      ),

      body: StreamBuilder<List<ItemCompra>>(
        stream: firestore.readItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _buildItemTile(items[i]),
          );
        },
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
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Checkbox(
          value: item.comprado,
          activeColor: Colors.green,
          onChanged: (v) async {
            item.comprado = v ?? false;
            await firestore.updateItem(item);
          },
        ),
        title: Text(
          item.nome,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: item.comprado ? TextDecoration.lineThrough : null,
            color: item.comprado ? Colors.grey : Colors.black,
          ),
        ),

        subtitle: Text(
          "${item.quantidade} un • ${item.categoria}",
          style: TextStyle(color: Colors.grey.shade700),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.preco != null)
              Text(
                "R\$ ${item.preco!.toStringAsFixed(2)}",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),

            const SizedBox(width: 12),

            IconButton(
              icon: const Icon(Icons.edit, size: 22),
              color: Colors.blueGrey.shade600,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ItemPage(itemCompra: item),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 22),
              color: Colors.red.shade400,
              onPressed: () => _confirmDelete(item),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(ItemCompra item) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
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
                await firestore.deleteItem(item.id!);
              },
            ),
          ],
        );
      },
    );
  }
}
