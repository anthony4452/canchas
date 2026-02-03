import 'package:flutter/material.dart';

// Screens
import 'screens/canchas/canchas_form_screen.dart';
import 'screens/clientes/clientes_form_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/canchas/canchas_screen.dart';
import 'screens/clientes/clientes_screen.dart';
import 'screens/login/register_scree.dart';
import 'screens/pagos/pagos_form_screen.dart';
import 'screens/pagos/pagos_screen.dart';
import 'screens/reservas/reservas_form_screen.dart';
import 'screens/reservas/reservas_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Canchas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/registrar': (context) => const RegistrarScreen(),

        '/home': (context) => const HomeScreen(),

        '/canchas': (context) => const CanchaScreen(),
        '/canchas/form': (context) => const CanchaFormScreen(),

        '/clientes': (context) => const ClienteScreen(),
        '/clientes/form': (context) => const ClienteFormScreen(),

        '/pagos': (context) => const PagosScreen(),

        '/pagos/form': (context) => const PagoFormScreen(),
        '/reservas': (context) => const ReservasScreen(),
        '/reservas/form': (context) => const ReservaFormScreen(),
      },
    );
  }
}
