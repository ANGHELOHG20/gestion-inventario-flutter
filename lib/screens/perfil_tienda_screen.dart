import 'package:flutter/material.dart';
import '../services/data_manager.dart';
import '../services/theme_manager.dart'; // <--- IMPORT AGREGADO
import 'main_menu.dart';

class PerfilTiendaScreen extends StatefulWidget {
  const PerfilTiendaScreen({super.key});
  @override
  State<PerfilTiendaScreen> createState() => _PerfilTiendaScreenState();
}

class _PerfilTiendaScreenState extends State<PerfilTiendaScreen> {
  final nombreCtrl = TextEditingController();
  final direccionCtrl = TextEditingController();
  final telefonoCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  String _moneda = 'Q';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final perfil = await DataManager.cargarPerfilTienda();
    if (mounted) {
      setState(() {
        nombreCtrl.text = perfil['nombre']!;
        direccionCtrl.text = perfil['direccion']!;
        telefonoCtrl.text = perfil['telefono']!;
        emailCtrl.text = perfil['email']!;
        _moneda = perfil['moneda']!;
      });
    }
  }

  Future<void> _guardar() async {
    if (nombreCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre de la tienda es obligatorio'), backgroundColor: Colors.red),
      );
      return;
    }

    await DataManager.guardarPerfilTienda(
      nombreCtrl.text.trim(),
      direccionCtrl.text.trim(),
      telefonoCtrl.text.trim(),
      emailCtrl.text.trim(),
      _moneda,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Perfil guardado. Los cambios se reflejan en toda la app.'), backgroundColor: Colors.green),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainMenu()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 10),
        const CircleAvatar(
          radius: 50,
          backgroundColor: Colors.teal,
          child: Icon(Icons.storefront, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text('Perfil de la Tienda', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre de la tienda', border: OutlineInputBorder(), prefixIcon: Icon(Icons.store))),
        const SizedBox(height: 12),
        TextField(controller: direccionCtrl, decoration: const InputDecoration(labelText: 'Dirección', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on))),
        const SizedBox(height: 12),
        TextField(controller: telefonoCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
        const SizedBox(height: 12),
        TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _moneda,
          decoration: const InputDecoration(labelText: 'Moneda', border: OutlineInputBorder(), prefixIcon: Icon(Icons.attach_money)),
          items: const [
            DropdownMenuItem(value: 'Q', child: Text('Quetzal (Q)')),
            DropdownMenuItem(value: '\$', child: Text('Dólar (\$)')),
            DropdownMenuItem(value: '€', child: Text('Euro (€)')),
            DropdownMenuItem(value: 'MXN', child: Text('Peso Mexicano (MXN)')),
            DropdownMenuItem(value: 'COP', child: Text('Peso Colombiano (COP)')),
            DropdownMenuItem(value: 'S/', child: Text('Sol Peruano (S/)')),
          ],
          onChanged: (v) => setState(() => _moneda = v!),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _guardar,
          icon: const Icon(Icons.save),
          label: const Text('Guardar Cambios'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
          ),
        ),

        const SizedBox(height: 30),
        const Divider(),
        const SizedBox(height: 10),

        // 👇 AQUÍ ESTÁ EL INTERRUPTOR 👇
        Card(
          elevation: 2,
          child: SwitchListTile(
            title: const Text('Modo Oscuro', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Cambiar la apariencia de la aplicación'),
            secondary: const Icon(Icons.dark_mode, color: Colors.teal),
            value: ThemeManager.themeNotifier.value == ThemeMode.dark,
            onChanged: (bool value) {
              ThemeManager.cambiarTema(value);
              setState(() {}); // Refresca el switch
            },
          ),
        ),

        const SizedBox(height: 20),
        Card(
          color: Colors.teal[50],
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ℹ️ Información', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 8),
                Text('• Todos los datos se guardan automáticamente en el teléfono.'),
                Text('• El perfil se usa para mostrar tu moneda en el inventario.'),
                Text('• No necesitas internet para usar la app.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30), // Espacio extra para que no quede pegado abajo
      ],
    );
  }
}