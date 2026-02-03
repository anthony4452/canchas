import 'package:flutter/material.dart';
import '../../models/cancha_model.dart';
import '../../repositories/canchas_repository.dart';

class CanchaScreen extends StatefulWidget {
  const CanchaScreen({super.key});

  @override
  State<CanchaScreen> createState() => _CanchaScreenState();
}

class _CanchaScreenState extends State<CanchaScreen> {
  final CanchaRepository repo = CanchaRepository();
  List<CanchaModel> canchas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarCanchas();
  }

  Future<void> cargarCanchas() async {
    setState(() => cargando = true);
    canchas = await repo.getAll();
    setState(() => cargando = false);
  }

  void eliminarCancha(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Cancha"),
        content: const Text("¿Deseas eliminar esta cancha?"),
        actions: [
          TextButton(
            onPressed: () async {
              await repo.delete(id);
              Navigator.pop(context);
              cargarCanchas();
            },
            child: const Text("Si"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Listado de Canchas")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : canchas.isEmpty
          ? const Center(child: Text("No existen canchas"))
          : ListView.builder(
              itemCount: canchas.length,
              itemBuilder: (context, i) {
                final cancha = canchas[i];
                return Card(
                  child: ListTile(
                    title: Text("${cancha.tipo} - ${cancha.ubicacion}"),
                    subtitle: Text(
                      "Capacidad: ${cancha.capacidad} | Estado: ${cancha.estado}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              '/canchas/form',
                              arguments: cancha,
                            );
                            cargarCanchas();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarCancha(cancha.idCancha!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/canchas/form');
          cargarCanchas();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
