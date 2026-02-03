import 'package:flutter/material.dart';
import '../../models/usuario_model.dart';
import '../../repositories/login_repository.dart';

class RegistrarScreen extends StatefulWidget {
  const RegistrarScreen({super.key});

  @override
  State<RegistrarScreen> createState() => _RegistrarScreenState();
}

class _RegistrarScreenState extends State<RegistrarScreen> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final LoginRepository _usuarioRepository = LoginRepository();

  String? mensaje;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Usuario')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passController,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _registrar,
              child: const Text('Registrar'),
            ),
            if (mensaje != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  mensaje!,
                  style: const TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _registrar() async {
    final nuevoUsuario = UsuarioModel(
      nombre: _nombreController.text,
      email: _emailController.text,
      password: _passController.text,
      estado: "ACTIVO",
    );

    await _usuarioRepository.create(nuevoUsuario);

    setState(() {
      mensaje = "Usuario registrado correctamente";
    });

    // Opcional: regresar al login
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context);
    });
  }
}
