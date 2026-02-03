import 'package:flutter/material.dart';
import '../../models/pago_model.dart';
import '../../repositories/pagos_repository.dart';
import '../../models/reserva_model.dart';
import '../../repositories/reservas_repository.dart';
import '../../repositories/canchas_repository.dart';
import '../../services/app_state.dart';

class PagoFormScreen extends StatefulWidget {
  const PagoFormScreen({super.key});

  @override
  State<PagoFormScreen> createState() => _PagoFormScreenState();
}

class _PagoFormScreenState extends State<PagoFormScreen> {
  final formKey = GlobalKey<FormState>();

  final montoController = TextEditingController();
  final fechaController = TextEditingController();

  PagoModel? pagoGlobal;
  List<ReservaModel> reservas = [];
  int? reservaSeleccionada;
  String metodoSeleccionado = "EFECTIVO";
  String estadoSeleccionado = "PENDIENTE";
  bool datosListos = false;
  bool argsProcessados = false;

  @override
  void dispose() {
    montoController.dispose();
    fechaController.dispose();
    super.dispose();
  }

  Future<void> cargarReservas() async {
    reservas = await ReservaRepository().getAll();

    if (reservaSeleccionada != null && pagoGlobal == null) {
      await _cargarMontoDeReserva(reservaSeleccionada!);
    }

    setState(() => datosListos = true);
  }

  Future<void> _cargarMontoDeReserva(int idReserva) async {
    try {
      final reserva = reservas.firstWhere((r) => r.idReserva == idReserva);
      final canchaRepo = CanchaRepository();
      final todasCanchas = await canchaRepo.getAll();
      final cancha = todasCanchas.firstWhere(
        (c) => c.idCancha == reserva.idCancha,
      );

      montoController.text = cancha.precioHora.toString();
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argsProcessados) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        pagoGlobal = args as PagoModel;

        montoController.text = pagoGlobal!.monto.toString();
        fechaController.text = pagoGlobal!.fechaPago;
        metodoSeleccionado = pagoGlobal!.metodoPago;
        estadoSeleccionado = pagoGlobal!.estadoPago;
        reservaSeleccionada = pagoGlobal!.idReserva;
      }
      argsProcessados = true;
    }

    cargarReservas();
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: pagoGlobal != null
          ? DateTime.parse(pagoGlobal!.fechaPago)
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      fechaController.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = pagoGlobal != null;

    if (!datosListos) {
      return Scaffold(
        appBar: AppBar(title: Text(esEditar ? "Editar Pago" : "Insertar Pago")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(esEditar ? "Editar Pago" : "Insertar Pago")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<int>(
                value: reservaSeleccionada,
                items: reservas
                    .map(
                      (r) => DropdownMenuItem<int>(
                        value: r.idReserva,
                        child: Text("Reserva #${r.idReserva} - ${r.fecha}"),
                      ),
                    )
                    .toList(),
                onChanged: (value) async {
                  setState(() => reservaSeleccionada = value);
                  if (value != null) {
                    await _cargarMontoDeReserva(value);
                  }
                },
                validator: (v) => v == null ? "Seleccione una reserva" : null,
                decoration: const InputDecoration(
                  labelText: "Reserva",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: montoController,
                readOnly: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "El monto es requerido";
                  if (double.tryParse(v) == null)
                    return "Debe ser un número válido";
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: "Monto (Precio de la Cancha)",
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Color.fromARGB(255, 240, 240, 240),
                ),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: metodoSeleccionado,
                items: const [
                  DropdownMenuItem(value: "EFECTIVO", child: Text("Efectivo")),
                  DropdownMenuItem(value: "TARJETA", child: Text("Tarjeta")),
                  DropdownMenuItem(
                    value: "TRANSFERENCIA",
                    child: Text("Transferencia"),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => metodoSeleccionado = value!),
                decoration: const InputDecoration(
                  labelText: "Método de Pago",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: estadoSeleccionado,
                items: const [
                  DropdownMenuItem(
                    value: "PENDIENTE",
                    child: Text("Pendiente"),
                  ),
                  DropdownMenuItem(
                    value: "COMPLETADO",
                    child: Text("Completado"),
                  ),
                  DropdownMenuItem(
                    value: "CANCELADO",
                    child: Text("Cancelado"),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => estadoSeleccionado = value!),
                decoration: const InputDecoration(
                  labelText: "Estado del Pago",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: fechaController,
                readOnly: true,
                onTap: _seleccionarFecha,
                validator: (v) =>
                    v == null || v.isEmpty ? "La fecha es requerida" : null,
                decoration: const InputDecoration(
                  labelText: "Fecha de Pago",
                  prefixIcon: Icon(Icons.calendar_today),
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
                          final pagoRepo = PagoRepository();
                          final canchaRepo = CanchaRepository();
                          final appState = AppState();

                          final data = PagoModel(
                            idPago: pagoGlobal?.idPago,
                            idReserva: reservaSeleccionada!,
                            monto: double.parse(montoController.text),
                            metodoPago: metodoSeleccionado,
                            estadoPago: estadoSeleccionado,
                            fechaPago: fechaController.text,
                          );

                          if (estadoSeleccionado == "COMPLETADO") {
                            final reservaActual = reservas.firstWhere(
                              (r) => r.idReserva == reservaSeleccionada,
                            );
                            final todasCanchas = await canchaRepo.getAll();
                            final canchaActual = todasCanchas.firstWhere(
                              (c) => c.idCancha == reservaActual.idCancha,
                            );
                            canchaActual.estado = "DISPONIBLE";
                            await canchaRepo.edit(canchaActual);
                          }

                          if (esEditar) {
                            await pagoRepo.edit(data);
                            appState.onPagoEdited();
                          } else {
                            await pagoRepo.create(data);
                            appState.onPagoAdded();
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
