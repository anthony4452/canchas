import 'package:flutter/material.dart';
import '../../models/reserva_model.dart';
import '../../repositories/reservas_repository.dart';
import '../../repositories/canchas_repository.dart';
import '../../repositories/clientes_repository.dart';
import '../../models/cliente_model.dart';
import '../../models/cancha_model.dart';

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key});

  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  final ReservaRepository reservaRepo = ReservaRepository();
  final ClienteRepository clienteRepo = ClienteRepository();
  final CanchaRepository canchaRepo = CanchaRepository();

  List<ReservaModel> reservas = [];
  List<ClienteModel> clientes = [];
  List<CanchaModel> canchas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarReservas();
  }

  Future<void> cargarReservas() async {
    setState(() => cargando = true);

    reservas = await reservaRepo.getAll();
    clientes = await clienteRepo.getAll();
    canchas = await canchaRepo.getAll();

    setState(() => cargando = false);
  }

  void eliminarReserva(int id, int idCancha) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Reserva"),
        content: const Text("¿Deseas eliminar esta reserva?"),
        actions: [
          TextButton(
            onPressed: () async {
              // Liberar cancha
              final todasCanchas = await canchaRepo.getAll();
              final cancha = todasCanchas.firstWhere(
                (c) => c.idCancha == idCancha,
              );
              cancha.estado = "DISPONIBLE";
              await canchaRepo.edit(cancha);

              await reservaRepo.delete(id);
              Navigator.pop(context);
              cargarReservas();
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

  String _nombreCliente(int idCliente) {
    final cliente = clientes.firstWhere(
      (c) => c.idCliente == idCliente,
      orElse: () => ClienteModel(
        idCliente: 0,
        nombre: "Desconocido",
        cedula: "",
        telefono: "",
        email: "",
        estado: "INACTIVO",
      ),
    );
    return cliente.nombre;
  }

  String _tipoCancha(int idCancha) {
    final cancha = canchas.firstWhere(
      (c) => c.idCancha == idCancha,
      orElse: () => CanchaModel(
        idCancha: 0,
        tipo: "Desconocida",
        precioHora: 0,
        estado: "INACTIVA",
        ubicacion: "",
        capacidad: 0,
      ),
    );
    return cancha.tipo;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Listado de Reservas")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : reservas.isEmpty
          ? const Center(child: Text("No existen reservas"))
          : ListView.builder(
              itemCount: reservas.length,
              itemBuilder: (context, i) {
                final reserva = reservas[i];
                return Card(
                  child: ListTile(
                    title: Text("Fecha: ${reserva.fecha}"),
                    subtitle: Text(
                      "Cliente: ${_nombreCliente(reserva.idCliente)}\n"
                      "Cancha: ${_tipoCancha(reserva.idCancha)}\n"
                      "Hora: ${reserva.horaInicio} - ${reserva.horaFin}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              '/reservas/form',
                              arguments: reserva,
                            );
                            cargarReservas();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarReserva(
                            reserva.idReserva!,
                            reserva.idCancha,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/reservas/form');
          cargarReservas();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
