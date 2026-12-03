import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/movimiento.dart';
import '../services/data_manager.dart';
import '../utils/validaciones.dart';

class SalidasScreen extends StatefulWidget {
  const SalidasScreen({super.key});
  @override
  State<SalidasScreen> createState() => _SalidasScreenState();
}

class _SalidasScreenState extends State<SalidasScreen> {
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
        _movs = movs.where((m) => m.tipo == 'SALIDA').toList();
        _items = items;
      });
    }
  }

  void _nuevaSalida() {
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
            title: const Text('Registrar Salida / Venta'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Item>(
                      decoration: const InputDecoration(labelText: 'Producto *', border: OutlineInputBorder()),
                      isExpanded: true,
                      items: _items.where((i) => i.cantidad > 0).map((i) => DropdownMenuItem(
                        value: i,
                        child: Text('${i.nombre} (Stock: ${i.cantidad})', overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (v) => setSt(() => seleccionado = v),
                      validator: (v) => v == null ? 'Selecciona un producto' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: cantController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Cantidad a retirar *', border: OutlineInputBorder()),
                      validator: (v) {
                        final error = Validaciones.enteroPositivo(v);
                        if (error != null) return error;
                        final n = int.tryParse(v!);
                        if (seleccionado != null && n != null && n > seleccionado!.cantidad) {
                          return 'Stock insuficiente (solo hay ${seleccionado!.cantidad})';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: notaController,
                      decoration: const InputDecoration(labelText: 'Nota / Cliente (opcional)', border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final cant = int.parse(cantController.text.trim());
                  final idx = _items.indexWhere((i) => i.sku == seleccionado!.sku);
                  if (idx != -1) {
                    _items[idx].cantidad -= cant;
                    await DataManager.guardarInventario(_items);
                  }
                  final nuevoMov = Movimiento(
                    tipo: 'SALIDA',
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
                    const SnackBar(content: Text('✅ Salida registrada'), backgroundColor: Colors.green),
                  );
                },
                child: const Text('Registrar', style: TextStyle(color: Colors.white)),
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
          ? const Center(child: Text('No hay salidas registradas', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _movs.length,
        itemBuilder: (ctx, i) {
          final m = _movs.reversed.toList()[i];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.arrow_upward, color: Colors.white)),
              title: Text(m.nombreProducto),
              subtitle: Text('SKU: ${m.sku} | Cant: ${m.cantidad}\n${m.fecha.day}/${m.fecha.month}/${m.fecha.year} ${m.fecha.hour}:${m.fecha.minute.toString().padLeft(2, '0')}${m.nota.isNotEmpty ? ' | ${m.nota}' : ''}'),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red,
        icon: const Icon(Icons.remove),
        label: const Text('Nueva Salida'),
        onPressed: _nuevaSalida,
      ),
    );
  }
}