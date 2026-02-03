import 'package:flutter/material.dart';
import '../../models/pago_model.dart';
import '../../repositories/pagos_repository.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  final PagoRepository repo = PagoRepository();
  List<PagoModel> pagos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarPagos();
  }

  Future<void> cargarPagos() async {
    setState(() => cargando = true);
    pagos = await repo.getAll();
    setState(() => cargando = false);
  }

  void eliminarPago(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Pago"),
        content: const Text("¿Deseas eliminar este pago?"),
        actions: [
          TextButton(
            onPressed: () async {
              await repo.delete(id);
              Navigator.pop(context);
              cargarPagos();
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
      appBar: AppBar(title: const Text("Listado de Pagos")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : pagos.isEmpty
          ? const Center(child: Text("No existen pagos"))
          : ListView.builder(
              itemCount: pagos.length,
              itemBuilder: (context, i) {
                final pago = pagos[i];
                return Card(
                  child: ListTile(
                    title: Text("Monto: \$${pago.monto}"),
                    subtitle: Text(
                      "Método: ${pago.metodoPago} | Estado: ${pago.estadoPago}\n"
                      "Fecha: ${pago.fechaPago} | Reserva ID: ${pago.idReserva}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              '/pagos/form',
                              arguments: pago,
                            );
                            cargarPagos();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarPago(pago.idPago!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/pagos/form');
          cargarPagos();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
