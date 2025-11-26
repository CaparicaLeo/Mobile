import 'package:flutter/material.dart';
import 'package:p3/models/item_compra.dart';
import 'package:p3/services/firestore_service.dart';

class ItemPage extends StatefulWidget {
  final ItemCompra? itemCompra;

  const ItemPage({super.key, this.itemCompra});

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  final FirestoreService firestore = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  late ItemCompra item;

  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _obsController = TextEditingController();

  final categorias = [
    "Alimentos",
    "Bebidas",
    "Limpeza",
    "Higiene",
    "Hortifruti",
    "Carnes",
    "Padaria",
    "Outros",
  ];

  final prioridades = ["Alta", "Média", "Baixa"];

  bool saving = false;

  @override
  void initState() {
    super.initState();

    if (widget.itemCompra != null) {
      item = widget.itemCompra!;
      _nameController.text = item.nome;
      _qtyController.text = item.quantidade.toString();
      _priceController.text = item.preco?.toString() ?? "";
      _obsController.text = item.observacao ?? "";
    } else {
      item = ItemCompra(
        id: null,
        nome: "",
        quantidade: 1,
        categoria: "Outros",
        prioridade: "Média",
        dataAdicao: DateTime.now(),
        comprado: false,
      );
    }
  }

  Future<void> _save() async {
    if (saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);

    try {
      item.nome = _nameController.text.trim();
      item.quantidade = int.parse(_qtyController.text);
      item.preco = _priceController.text.isEmpty
          ? null
          : double.parse(_priceController.text.replaceAll(",", "."));
      item.observacao = _obsController.text.trim();

      if (item.id == null) {
        await firestore.createItem(item);
      } else {
        await firestore.updateItem(item);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao salvar: $e")),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  InputDecoration _input(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      labelStyle: TextStyle(color: Colors.grey.shade700),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.green, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),

      appBar: AppBar(
        title: Text(widget.itemCompra == null ? "Novo Item" : "Editar Item"),
        backgroundColor: Colors.green,
        elevation: 1,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: saving ? null : _save,
        backgroundColor: Colors.green,
        label: saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white, 
                  strokeWidth: 2,
                ),
              )
            : const Text("Salvar"),
        icon: saving ? null : const Icon(Icons.save),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _section("Dados do Produto"),

              TextFormField(
                controller: _nameController,
                decoration: _input("Nome"),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Informe o nome do item.";
                  }
                  if (value.length < 2) {
                    return "O nome é muito curto.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyController,
                      decoration: _input("Quantidade"),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return "Informe a quantidade.";
                        }
                        final n = int.tryParse(v);
                        if (n == null || n <= 0) {
                          return "Quantidade inválida.";
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: _input("Preço (opcional)"),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = double.tryParse(v.replaceAll(",", "."));
                        if (n == null || n < 0) {
                          return "Preço inválido.";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              _section("Classificação"),

              DropdownButtonFormField(
                value: item.categoria,
                decoration: _input("Categoria"),
                items: categorias
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => item.categoria = v!),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField(
                value: item.prioridade,
                decoration: _input("Prioridade"),
                items: prioridades
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => item.prioridade = v!),
              ),

              const SizedBox(height: 16),
              _section("Observações"),

              TextFormField(
                controller: _obsController,
                decoration: _input("Observação"),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}
