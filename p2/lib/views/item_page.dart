import 'package:flutter/material.dart';
import 'package:p2/helpers/item_compra_helper.dart';

class ItemPage extends StatefulWidget {
  final ItemCompra? itemCompra;

  const ItemPage({Key? key, this.itemCompra}) : super(key: key);

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  final _formKey = GlobalKey<FormState>();

  late ItemCompra _item;

  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _observationController = TextEditingController();

  final helper = ItemCompraHelper();

  final categorias = ["Alimentos", "Limpeza", "Higiene", "Bebidas", "Outros"];
  final prioridades = ["Baixa", "Média", "Alta"];

  @override
  void initState() {
    super.initState();

    if (widget.itemCompra == null) {
      _item = ItemCompra(
        nome: "",
        quantidade: 1,
        categoria: "Outros",
        prioridade: "Média",
        comprado: false,
      );
    } else {
      _item = ItemCompra.fromMap(widget.itemCompra!.toMap());
    }

    _nameController.text = _item.nome;
    _quantityController.text = _item.quantidade.toString();
    _priceController.text = _item.preco?.toString() ?? "";
    _observationController.text = _item.observacao ?? "";
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    _item.nome = _nameController.text;
    _item.quantidade = int.tryParse(_quantityController.text) ?? 1;
    _item.preco = double.tryParse(_priceController.text);
    _item.observacao = _observationController.text;

    if (_item.id == null) {
      await helper.saveItemCompra(_item);
    } else {
      await helper.updateItemCompra(_item);
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.green,
        centerTitle: true,
        elevation: 0,
        title: Text(
          widget.itemCompra == null ? "Novo Item" : "Editar Item",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label("Nome"),
              _input(_nameController, "Digite o nome", validator: (v) {
                if (v == null || v.isEmpty) return "Informe o nome";
                return null;
              }),
              const SizedBox(height: 20),

              _label("Quantidade"),
              _input(
                _quantityController,
                "Ex: 2",
                keyboard: TextInputType.number,
                validator: (v) {
                  if (int.tryParse(v ?? "") == null) {
                    return "Insira um número válido";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _label("Preço (opcional)"),
              _input(
                _priceController,
                "Ex: 10.50",
                keyboard: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),

              _label("Categoria"),
              _dropdown(
                value: _item.categoria,
                items: categorias,
                onChanged: (v) => setState(() => _item.categoria = v!),
              ),
              const SizedBox(height: 20),

              _label("Prioridade"),
              _dropdown(
                value: _item.prioridade,
                items: prioridades,
                onChanged: (v) => setState(() => _item.prioridade = v!),
              ),
              const SizedBox(height: 20),

              _label("Observação"),
              _input(_observationController, "Opcional", maxLines: 3),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _save,
                  child: const Text(
                    "Salvar",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String hint, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xfff3f3f3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xfff3f3f3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(border: InputBorder.none),
        items: items
            .map((e) =>
                DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
