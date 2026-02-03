import 'package:flutter/material.dart';
import '../../models/cancha_model.dart';
import '../../repositories/canchas_repository.dart';
import '../../services/app_state.dart';
import '../widgets/custom_text_form_field.dart';

class CanchaFormScreen extends StatefulWidget {
  const CanchaFormScreen({super.key});

  @override
  State<CanchaFormScreen> createState() => _CanchaFormScreenState();
}

class _CanchaFormScreenState extends State<CanchaFormScreen> {
  final formKey = GlobalKey<FormState>();

  final tipoController = TextEditingController();
  final precioController = TextEditingController();
  final ubicacionController = TextEditingController();
  final capacidadController = TextEditingController();
  String estadoSeleccionado = "DISPONIBLE";

  CanchaModel? canchaGlobal;
  bool argsProcessados = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argsProcessados) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        canchaGlobal = args as CanchaModel;

        tipoController.text = canchaGlobal!.tipo;
        precioController.text = canchaGlobal!.precioHora.toString();
        ubicacionController.text = canchaGlobal!.ubicacion;
        capacidadController.text = canchaGlobal!.capacidad.toString();
        estadoSeleccionado = canchaGlobal!.estado;
      }
      argsProcessados = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = canchaGlobal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEditar ? "Editar Cancha" : "Insertar Cancha"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              CustomTextFormField(
                label: "Tipo de Cancha",
                controller: tipoController,
                requerido: true,
                icon: Icons.sports_soccer,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Precio por Hora",
                controller: precioController,
                requerido: true,
                icon: Icons.attach_money,
                numerico: true,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Ubicación",
                controller: ubicacionController,
                requerido: true,
                icon: Icons.location_on,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Capacidad",
                controller: capacidadController,
                requerido: true,
                icon: Icons.people,
                numerico: true,
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: estadoSeleccionado,
                items: const [
                  DropdownMenuItem(
                    value: "DISPONIBLE",
                    child: Text("Disponible"),
                  ),
                  DropdownMenuItem(value: "OCUPADA", child: Text("Ocupada")),
                  DropdownMenuItem(
                    value: "MANTENIMIENTO",
                    child: Text("Mantenimiento"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    estadoSeleccionado = value!;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Estado",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final repo = CanchaRepository();
                          final appState = AppState();

                          final data = CanchaModel(
                            idCancha: canchaGlobal?.idCancha,
                            tipo: tipoController.text,
                            precioHora: double.parse(precioController.text),
                            estado: estadoSeleccionado,
                            ubicacion: ubicacionController.text,
                            capacidad: int.parse(capacidadController.text),
                          );

                          if (esEditar) {
                            await repo.edit(data);
                            appState.onCanchaEdited();
                          } else {
                            await repo.create(data);
                            appState.onCanchaAdded();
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
