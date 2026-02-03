import 'package:flutter/material.dart';
import '../../models/cliente_model.dart';
import '../../repositories/clientes_repository.dart';

class ClienteScreen extends StatefulWidget {
  const ClienteScreen({super.key});

  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  final ClienteRepository repo = ClienteRepository();
  List<ClienteModel> clientes = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarClientes();
  }

  Future<void> cargarClientes() async {
    setState(() => cargando = true);
    clientes = await repo.getAll();
    setState(() => cargando = false);
  }

  void eliminarCliente(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Cliente"),
        content: const Text("¿Deseas eliminar este cliente?"),
        actions: [
          TextButton(
            onPressed: () async {
              await repo.delete(id);
              Navigator.pop(context);
              cargarClientes();
            },
            child: const Text("Sí"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
        ],
      ),
    );
  }

  Widget _estadoBadge(String estado) {
    Color color;
    switch (estado.toUpperCase()) {
      case "ACTIVO":
        color = Colors.green;
        break;
      case "INACTIVO":
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        estado,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Listado de Clientes")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : clientes.isEmpty
          ? const Center(child: Text("No existen clientes"))
          : ListView.builder(
              itemCount: clientes.length,
              itemBuilder: (context, i) {
                final cliente = clientes[i];
                return Card(
                  child: ListTile(
                    title: Text(cliente.nombre),
                    subtitle: Row(
                      children: [
                        Expanded(child: Text(cliente.email)),
                        const SizedBox(width: 8),
                        _estadoBadge(
                          cliente.estado,
                        ), // 🔹 Estado pequeño al lado del correo
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              '/clientes/form',
                              arguments: cliente,
                            );
                            cargarClientes();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarCliente(cliente.idCliente!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/clientes/form');
          cargarClientes();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
