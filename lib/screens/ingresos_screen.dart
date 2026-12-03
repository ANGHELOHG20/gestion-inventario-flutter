import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/movimiento.dart';
import '../services/data_manager.dart';
import '../utils/validaciones.dart';

class IngresosScreen extends StatefulWidget {
  const IngresosScreen({super.key});
  @override
  State<IngresosScreen> createState() => _IngresosScreenState();
}

class _IngresosScreenState extends State<IngresosScreen> {
  List<Movimiento> _movs = [];
  List<Item> _items = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final movs = await DataManager.cargarMovimientos();
    final items = await DataManager.cargarInventario();
    if (mounted) {
      setState(() {
        _movs = movs.where((m) => m.tipo == 'INGRESO').toList();
        _items = items;
      });
    }
  }

  void _nuevoIngreso() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero agrega productos al inventario'), backgroundColor: Colors.orange),
      );
      return;
    }
    Item? seleccionado;
    final cantController = TextEditingController();
    final notaController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        final formKey = GlobalKey<FormState>();
        return StatefulBuilder(
          builder: (ctx, setSt) => AlertDialog(
            title: const Text('Registrar Ingreso'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Item>(
                      decoration: const InputDecoration(labelText: 'Producto *', border: OutlineInputBorder()),
                      isExpanded: true,
                      items: _items.map((i) => DropdownMenuItem(
                        value: i,
                        child: Text('${i.nombre} (${i.sku})', overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (v) => setSt(() => seleccionado = v),
                      validator: (v) => v == null ? 'Selecciona un producto' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: cantController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Cantidad a ingresar *', border: OutlineInputBorder()),
                      validator: Validaciones.enteroPositivo,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: notaController,
                      decoration: const InputDecoration(labelText: 'Nota (opcional)', border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final cant = int.parse(cantController.text.trim());
                  final idx = _items.indexWhere((i) => i.sku == seleccionado!.sku);
                  if (idx != -1) {
                    _items[idx].cantidad += cant;
                    await DataManager.guardarInventario(_items);
                  }
                  final nuevoMov = Movimiento(
                    tipo: 'INGRESO',
                    sku: seleccionado!.sku,
                    nombreProducto: seleccionado!.nombre,
                    cantidad: cant,
                    fecha: DateTime.now(),
                    nota: notaController.text,
                  );
                  final todos = await DataManager.cargarMovimientos();
                  todos.add(nuevoMov);
                  await DataManager.guardarMovimientos(todos);
                  if (mounted) Navigator.pop(ctx);
                  _cargar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Ingreso registrado'), backgroundColor: Colors.green),
                  );
                },
                child: const Text('Registrar'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _movs.isEmpty
          ? const Center(child: Text('No hay ingresos registrados', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _movs.length,
        itemBuilder: (ctx, i) {
          final m = _movs.reversed.toList()[i];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.arrow_downward, color: Colors.white)),
              title: Text(m.nombreProducto),
              subtitle: Text('SKU: ${m.sku} | Cant: ${m.cantidad}\n${m.fecha.day}/${m.fecha.month}/${m.fecha.year} ${m.fecha.hour}:${m.fecha.minute.toString().padLeft(2, '0')}${m.nota.isNotEmpty ? ' | ${m.nota}' : ''}'),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Ingreso'),
        onPressed: _nuevoIngreso,
      ),
    );
  }
}