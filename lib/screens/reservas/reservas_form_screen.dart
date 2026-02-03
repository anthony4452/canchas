import 'package:flutter/material.dart';
import '../../models/reserva_model.dart';
import '../../repositories/reservas_repository.dart';
import '../../models/cliente_model.dart';
import '../../repositories/clientes_repository.dart';
import '../../models/cancha_model.dart';
import '../../repositories/canchas_repository.dart';
import '../../services/app_state.dart';

class ReservaFormScreen extends StatefulWidget {
  const ReservaFormScreen({super.key});

  @override
  State<ReservaFormScreen> createState() => _ReservaFormScreenState();
}

class _ReservaFormScreenState extends State<ReservaFormScreen> {
  final formKey = GlobalKey<FormState>();

  final fechaController = TextEditingController();
  final horaInicioController = TextEditingController();
  final horaFinController = TextEditingController();

  ReservaModel? reservaGlobal;
  List<ClienteModel> clientes = [];
  List<CanchaModel> canchas = [];
  int? clienteSeleccionado;
  int? canchaSeleccionada;
  bool datosListos = false;
  bool argsProcessados = false;

  @override
  void dispose() {
    fechaController.dispose();
    horaInicioController.dispose();
    horaFinController.dispose();
    super.dispose();
  }

  Future<void> cargarDatos() async {
    // 🔹 Solo clientes ACTIVOS
    final todosClientes = await ClienteRepository().getAll();
    clientes = todosClientes.where((c) => c.estado == "ACTIVO").toList();

    final todasCanchas = await CanchaRepository().getAll();

    if (reservaGlobal != null) {
      canchas = todasCanchas
          .where(
            (c) =>
                c.estado == "DISPONIBLE" ||
                c.idCancha == reservaGlobal!.idCancha,
          )
          .toList();
    } else {
      canchas = todasCanchas.where((c) => c.estado == "DISPONIBLE").toList();
    }

    setState(() => datosListos = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argsProcessados) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        reservaGlobal = args as ReservaModel;

        fechaController.text = reservaGlobal!.fecha;
        horaInicioController.text = reservaGlobal!.horaInicio;
        horaFinController.text = reservaGlobal!.horaFin;
        clienteSeleccionado = reservaGlobal!.idCliente;
        canchaSeleccionada = reservaGlobal!.idCancha;
      }
      argsProcessados = true;
    }

    cargarDatos();
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: reservaGlobal != null
          ? DateTime.parse(reservaGlobal!.fecha)
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      fechaController.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> _seleccionarHora(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      controller.text =
          "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
    }
  }

  bool _validarHoras() {
    try {
      final inicioParts = horaInicioController.text.split(":");
      final finParts = horaFinController.text.split(":");

      final inicio = Duration(
        hours: int.parse(inicioParts[0]),
        minutes: int.parse(inicioParts[1]),
      );
      final fin = Duration(
        hours: int.parse(finParts[0]),
        minutes: int.parse(finParts[1]),
      );

      if (fin <= inicio) return false; // fin debe ser mayor
      if (fin - inicio > const Duration(hours: 2))
        return false; // máximo 2 horas
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = reservaGlobal != null;

    if (!datosListos) {
      return Scaffold(
        appBar: AppBar(
          title: Text(esEditar ? "Editar Reserva" : "Insertar Reserva"),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(esEditar ? "Editar Reserva" : "Insertar Reserva"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: fechaController,
                readOnly: true,
                onTap: _seleccionarFecha,
                decoration: const InputDecoration(
                  labelText: "Fecha",
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "La fecha es requerida" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: horaInicioController,
                readOnly: true,
                onTap: () => _seleccionarHora(horaInicioController),
                decoration: const InputDecoration(
                  labelText: "Hora Inicio",
                  prefixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty
                    ? "La hora de inicio es requerida"
                    : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: horaFinController,
                readOnly: true,
                onTap: () => _seleccionarHora(horaFinController),
                decoration: const InputDecoration(
                  labelText: "Hora Fin",
                  prefixIcon: Icon(Icons.access_time_filled),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "La hora de fin es requerida";
                  }
                  if (!_validarHoras()) {
                    return "La reserva debe durar máximo 2 horas y mayor que inicio";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<int>(
                value: clienteSeleccionado,
                items: clientes
                    .map(
                      (c) => DropdownMenuItem<int>(
                        value: c.idCliente,
                        child: Text(c.nombre),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => clienteSeleccionado = value),
                validator: (v) => v == null ? "Seleccione un cliente" : null,
                decoration: const InputDecoration(
                  labelText: "Cliente",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<int>(
                value: canchaSeleccionada,
                items: canchas
                    .map(
                      (c) => DropdownMenuItem<int>(
                        value: c.idCancha,
                        child: Text("${c.tipo} - ${c.ubicacion}"),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => canchaSeleccionada = value),
                validator: (v) => v == null ? "Seleccione una cancha" : null,
                decoration: const InputDecoration(
                  labelText: "Cancha",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final reservaRepo = ReservaRepository();
                          final canchaRepo = CanchaRepository();
                          final appState = AppState();

                          final data = ReservaModel(
                            idReserva: reservaGlobal?.idReserva,
                            fecha: fechaController.text,
                            horaInicio: horaInicioController.text,
                            horaFin: horaFinController.text,
                            idCliente: clienteSeleccionado!,
                            idCancha: canchaSeleccionada!,
                          );

                          if (esEditar) {
                            await reservaRepo.edit(data);
                            appState.onReservaEdited();
                          } else {
                            await reservaRepo.create(data);

                            // Cambiar cancha a OCUPADA
                            final canchaActual = canchas.firstWhere(
                              (c) => c.idCancha == canchaSeleccionada,
                            );
                            canchaActual.estado = "OCUPADA";
                            await canchaRepo.edit(canchaActual);
                            appState.onReservaAdded();
                          }

                          Navigator.pop(context, true);
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Guardar"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Cancelar"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
