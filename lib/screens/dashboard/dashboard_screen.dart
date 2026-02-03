import 'package:flutter/material.dart';

import '../../repositories/canchas_repository.dart';
import '../../repositories/pagos_repository.dart';
import '../../repositories/reservas_repository.dart';
import '../../repositories/clientes_repository.dart';
import '../../services/app_state.dart';
import 'widgets/animated_card.dart';
import 'widgets/occupancy_progress.dart';
import 'widgets/income_chart.dart';
import 'widgets/most_used_fields.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final reservaRepo = ReservaRepository();
  final pagoRepo = PagoRepository();
  final canchaRepo = CanchaRepository();
  final clienteRepo = ClienteRepository();
  final appState = AppState();

  int reservasHoy = 0;
  int totalCanchas = 0;
  int totalClientes = 0;
  double ingresosTotales = 0;
  double porcentajeOcupacion = 0;
  Map<String, double> ingresosPorMes = {};
  Map<String, int> canchasUsadas = {};

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    // Escucha cambios en AppState
    appState.addListener(_onAppStateChanged);
    cargarDatos();
  }

  @override
  void dispose() {
    appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    // Cuando hay cambios, recarga los datos
    if (mounted) {
      cargarDatos();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // No hace nada aquí para evitar múltiples llamadas
  }

  Future<void> cargarDatos() async {
    if (!mounted) return;

    setState(() => cargando = true);

    try {
      // 🔹 Clientes
      final clientes = await clienteRepo.getAll();
      totalClientes = clientes.length;

      // 🔹 Canchas
      final canchas = await canchaRepo.getAll();
      totalCanchas = canchas.length;

      // 🔹 Reservas
      final reservas = await reservaRepo.getAll();
      final hoy = DateTime.now().toIso8601String().substring(0, 10);
      reservasHoy = reservas.where((r) => r.fecha.startsWith(hoy)).length;

      // 🔹 Pagos
      final pagos = await pagoRepo.getAll();
      final pagosCompletados = pagos
          .where((p) => p.estadoPago == "COMPLETADO")
          .toList();
      ingresosTotales = pagosCompletados.fold(0.0, (sum, p) => sum + p.monto);

      // Agrupar ingresos por mes
      final Map<String, double> ingresosMes = {};
      for (var p in pagosCompletados) {
        try {
          final fecha = DateTime.parse(p.fechaPago);
          final mes = _nombreMes(fecha.month);
          ingresosMes[mes] = (ingresosMes[mes] ?? 0) + p.monto;
        } catch (_) {}
      }
      ingresosPorMes = ingresosMes;

      // 🔹 Ocupación - Contar cuántas canchas están OCUPADAS
      final canchasOcupadas = canchas
          .where((c) => c.estado == "OCUPADA")
          .length;
      porcentajeOcupacion = totalCanchas > 0
          ? canchasOcupadas / totalCanchas
          : 0;

      // 🔹 Canchas Más Usadas
      final Map<String, int> canchasMap = {};
      for (var cancha in canchas) {
        final cantidadReservas = reservas
            .where((r) => r.idCancha == cancha.idCancha)
            .length;
        if (cantidadReservas > 0) {
          canchasMap['${cancha.tipo} - ${cancha.ubicacion}'] = cantidadReservas;
        }
      }
      canchasUsadas = canchasMap;
    } catch (e) {
      debugPrint('Error cargando datos del dashboard: $e');
    }

    if (mounted) {
      setState(() => cargando = false);
    }
  }

  String _nombreMes(int mes) {
    const meses = [
      "Enero",
      "Febrero",
      "Marzo",
      "Abril",
      "Mayo",
      "Junio",
      "Julio",
      "Agosto",
      "Septiembre",
      "Octubre",
      "Noviembre",
      "Diciembre",
    ];
    return meses[mes - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Cards superiores - Fila 1
          Row(
            children: [
              Expanded(
                child: AnimatedCard(
                  title: 'Reservas Hoy',
                  value: reservasHoy.toString(),
                  icon: Icons.calendar_today,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedCard(
                  title: 'Ingresos',
                  value: '\$${ingresosTotales.toStringAsFixed(2)}',
                  icon: Icons.attach_money,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // Cards superiores - Fila 2
          Row(
            children: [
              Expanded(
                child: AnimatedCard(
                  title: 'Canchas',
                  value: totalCanchas.toString(),
                  icon: Icons.sports_soccer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedCard(
                  title: 'Clientes',
                  value: totalClientes.toString(),
                  icon: Icons.people,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Ocupación
          OccupancyProgress(percentage: porcentajeOcupacion),

          const SizedBox(height: 20),

          // Canchas más usadas
          MostUsedFieldsWidget(canchasUsadas: canchasUsadas),

          const SizedBox(height: 20),

          // Gráfico de ingresos por mes
          IncomeChart(ingresosPorMes: ingresosPorMes),
        ],
      ),
    );
  }
}
