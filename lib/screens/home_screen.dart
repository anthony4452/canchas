import 'package:flutter/material.dart';
import 'dashboard/dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: DashboardScreen(),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.green),
              child: Text(
                'Gestión de Canchas',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            _item(context, 'Canchas', '/canchas'),
            _item(context, 'Clientes', '/clientes'),
            _item(context, 'Reservas', '/reservas'),
            _item(context, 'Pagos', '/pagos'),
          ],
        ),
      ),
    );
  }

  static ListTile _item(BuildContext context, String text, String route) {
    return ListTile(
      title: Text(text),
      onTap: () {
        Navigator.of(context).pop();
        Navigator.of(context).pushNamed(route);
      },
    );
  }
}
