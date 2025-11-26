import 'package:flutter/material.dart';
import 'package:p3/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmController = TextEditingController();

  final AuthService auth = AuthService();

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(title: Text(msg)),
    );
  }

  void _loading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _register() async {
    final email = emailController.text.trim();
    final senha = senhaController.text.trim();
    final confirm = confirmController.text.trim();

    if (email.isEmpty || senha.isEmpty || confirm.isEmpty) {
      return _showError("Preencha todos os campos.");
    }

    if (senha != confirm) {
      return _showError("As senhas não conferem.");
    }

    _loading();

    final result = await auth.register(email, senha);

    Navigator.pop(context); 

    if (result == null) {
      Navigator.pop(context); 
      return;
    }

    switch (result) {
      case "email-already-in-use":
        return _showError("Já existe um usuário com esse email.");
      case "weak-password":
        return _showError("Senha muito fraca.");
      case "invalid-email":
        return _showError("Email inválido.");
      default:
        return _showError("Erro: $result");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_add, size: 90, color: Colors.green),
                const SizedBox(height: 20),

                const Text(
                  "Criar Conta",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: senhaController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Senha",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Confirmar Senha",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _register,
                  child: const Text(
                    "Registrar",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 20),

                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    "Já tem conta? Fazer login",
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
