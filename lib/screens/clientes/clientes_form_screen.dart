import 'package:flutter/material.dart';
import '../../models/cliente_model.dart';
import '../../repositories/clientes_repository.dart';
import '../../services/app_state.dart';
import '../widgets/custom_text_form_field.dart';

class ClienteFormScreen extends StatefulWidget {
  const ClienteFormScreen({super.key});

  @override
  State<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends State<ClienteFormScreen> {
  final formKey = GlobalKey<FormState>();

  final cedulaController = TextEditingController();
  final nombreController = TextEditingController();
  final telefonoController = TextEditingController();
  final emailController = TextEditingController();
  String estadoSeleccionado = "ACTIVO";

  ClienteModel? clienteGlobal;
  bool argsProcessados = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argsProcessados) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        clienteGlobal = args as ClienteModel;

        cedulaController.text = clienteGlobal!.cedula;
        nombreController.text = clienteGlobal!.nombre;
        telefonoController.text = clienteGlobal!.telefono;
        emailController.text = clienteGlobal!.email;
        estadoSeleccionado = clienteGlobal!.estado;
      }
      argsProcessados = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = clienteGlobal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEditar ? "Editar Cliente" : "Insertar Cliente"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              CustomTextFormField(
                label: "Cédula",
                controller: cedulaController,
                requerido: true,
                icon: Icons.credit_card,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Nombre",
                controller: nombreController,
                requerido: true,
                icon: Icons.person,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Teléfono",
                controller: telefonoController,
                requerido: true,
                icon: Icons.phone,
                numerico: true,
              ),
              const SizedBox(height: 15),

              CustomTextFormField(
                label: "Email",
                controller: emailController,
                requerido: true,
                icon: Icons.email,
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: estadoSeleccionado,
                items: const [
                  DropdownMenuItem(value: "ACTIVO", child: Text("Activo")),
                  DropdownMenuItem(value: "INACTIVO", child: Text("Inactivo")),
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
                          final repo = ClienteRepository();
                          final appState = AppState();

                          final data = ClienteModel(
                            idCliente: clienteGlobal?.idCliente,
                            cedula: cedulaController.text,
                            nombre: nombreController.text,
                            telefono: telefonoController.text,
                            email: emailController.text,
                            estado: estadoSeleccionado,
                          );

                          if (esEditar) {
                            await repo.edit(data);
                            appState.onClienteEdited();
                          } else {
                            await repo.create(data);
                            appState.onClienteAdded();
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
