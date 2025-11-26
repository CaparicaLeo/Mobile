import 'package:apkinvertexto/service/invertexto_service.dart';
import 'package:flutter/material.dart';

class BuscaCepPage extends StatefulWidget {
  const BuscaCepPage({super.key});

  @override
  State<BuscaCepPage> createState() => _BuscaCepPageState();
}

class _BuscaCepPageState extends State<BuscaCepPage> {
  final _cepController = TextEditingController();
  final _apiService = InvertextoService();
  Future<Map<String, dynamic>>? _cepFuture;

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _buscarCEP() {
    final cepLimpo = _cepController.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Validação de entrada: CEP deve ter 8 dígitos
    if (cepLimpo.isEmpty) {
      _showErrorSnackBar('O campo CEP não pode estar vazio.');
      return;
    }
    if (cepLimpo.length != 8) {
      _showErrorSnackBar('CEP inválido. Um CEP deve conter 8 dígitos.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _cepFuture = _apiService.buscaCEP(cepLimpo);
    });
  }

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/imgs/image.png',
              fit: BoxFit.contain,
              height: 40,
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cepController,
                    decoration: const InputDecoration(
                      labelText: "Digite o CEP",
                      labelStyle: TextStyle(color: Colors.white),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white54),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    onSubmitted: (_) => _buscarCEP(),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white, size: 30),
                  onPressed: _buscarCEP,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(child: _buildFutureBuilder()),
          ],
        ),
      ),
    );
  }

  Widget _buildFutureBuilder() {
    if (_cepFuture == null) {
      return const Center(
        child: Text(
          'Digite um CEP e pressione buscar.',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _cepFuture,
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.waiting:
          case ConnectionState.none:
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 5.0,
              ),
            );
          default:
            if (snapshot.hasError) {
              final error = snapshot.error;
              String errorMessage = "Ocorreu um erro desconhecido.";
              if (error is ApiException) {
                errorMessage = error.message;
              }
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Nenhum dado encontrado para este CEP.',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              );
            } else {
              return _buildResultadoWidget(snapshot.data!);
            }
        }
      },
    );
  }

  Widget _buildResultadoWidget(Map<String, dynamic> data) {
    Widget infoTile(String title, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              height: 1.5,
            ),
            children: [
              TextSpan(
                text: '$title: ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: value),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          infoTile('CEP', data['cep'] ?? 'Não informado'),
          const Divider(color: Colors.white24),
          infoTile('Logradouro', data['logradouro'] ?? 'Não informado'),
          infoTile('Bairro', data['bairro'] ?? 'Não informado'),
          infoTile('Cidade', data['cidade'] ?? 'Não informado'),
          infoTile('Estado', data['uf'] ?? 'Não informado'),
        ],
      ),
    );
  }
}
