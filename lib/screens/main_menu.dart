import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/data_manager.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'inventario_screen.dart';
import 'ingresos_screen.dart';
import 'salidas_screen.dart';
import 'perfil_tienda_screen.dart';
import 'ventas_screen.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});
  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _selectedIndex = 0;
  String _nombreTienda = 'Mi Tienda';

  final List<Widget> _pantallas = [
    const DashboardScreen(),
    const PantallaInventario(),
    const VentasScreen(),
    const IngresosScreen(),
    const SalidasScreen(),
    const PerfilTiendaScreen(),
  ];

  final List<String> _titulos = ['Dashboard', 'Inventario',  'Nueva Venta','Ingresos', 'Salidas / Ventas', 'Perfil de Tienda'];

  @override
  void initState() {
    super.initState();
    _cargarNombreTienda();
  }

  Future<void> _cargarNombreTienda() async {
    final perfil = await DataManager.cargarPerfilTienda();
    if (mounted) setState(() => _nombreTienda = perfil['nombre']!);
  }

  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PantallaLogin()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titulos[_selectedIndex], style: const TextStyle(color: Colors.white, fontSize: 18)),
            Text(_nombreTienda, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.teal,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.store, color: Colors.white, size: 50),
                  const SizedBox(height: 10),
                  Text(_nombreTienda, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Text('Gestión Pro', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            _drawerItem(Icons.dashboard, 'Dashboard', 0),
            _drawerItem(Icons.inventory, 'Inventario', 1),
            _drawerItem(Icons.shopping_cart, 'Nueva Venta', 2),
            _drawerItem(Icons.arrow_downward, 'Ingresos', 3),
            _drawerItem(Icons.arrow_upward, 'Salidas', 4),
            _drawerItem(Icons.storefront, 'Perfil Tienda', 5),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
              onTap: cerrarSesion,
            ),
          ],
        ),
      ),
      body: _pantallas[_selectedIndex],
    );
  }

  Widget _drawerItem(IconData icon, String titulo, int index) {
    return ListTile(
      leading: Icon(icon, color: _selectedIndex == index ? Colors.teal : Colors.grey[700]),
      title: Text(titulo, style: TextStyle(color: _selectedIndex == index ? Colors.teal : Colors.black, fontWeight: _selectedIndex == index ? FontWeight.bold : FontWeight.normal)),
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context);
      },
    );
  }
}