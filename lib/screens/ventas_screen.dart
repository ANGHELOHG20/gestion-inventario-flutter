import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/movimiento.dart';
import '../services/data_manager.dart';

class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});
  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  List<Item> _items = [];
  Map<String, int> _carrito = {}; // SKU -> Cantidad
  String _moneda = 'Q';
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final items = await DataManager.cargarInventario();
    final perfil = await DataManager.cargarPerfilTienda();
    if (mounted) {
      setState(() {
        // Solo mostramos productos con stock
        _items = items.where((i) => i.cantidad > 0).toList();
        _moneda = perfil['moneda']!;
      });
    }
  }

  // Lógica del carrito
  void _agregarAlCarrito(Item item) {
    final cantActual = _carrito[item.sku] ?? 0;
    if (cantActual >= item.cantidad) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No hay más stock de ${item.nombre}'), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() {
      _carrito[item.sku] = cantActual + 1;
    });
  }

  void _quitarDelCarrito(Item item) {
    final cantActual = _carrito[item.sku] ?? 0;
    if (cantActual <= 1) {
      setState(() => _carrito.remove(item.sku));
    } else {
      setState(() => _carrito[item.sku] = cantActual - 1);
    }
  }

  double get _totalVenta {
    double total = 0;
    for (var entry in _carrito.entries) {
      final item = _items.firstWhere((i) => i.sku == entry.key);
      total += item.precioVenta * entry.value;
    }
    return total;
  }

  int get _totalItems => _carrito.values.fold(0, (sum, cant) => sum + cant);

  // Procesar el cobro
  Future<void> _cobrarVenta() async {
    if (_carrito.isEmpty) return;

    // Descontar stock
    final todosLosItems = await DataManager.cargarInventario();
    List<Movimiento> nuevosMovs = [];

    for (var entry in _carrito.entries) {
      final index = todosLosItems.indexWhere((i) => i.sku == entry.key);
      if (index != -1) {
        todosLosItems[index].cantidad -= entry.value;

        nuevosMovs.add(Movimiento(
          tipo: 'SALIDA',
          sku: todosLosItems[index].sku,
          nombreProducto: todosLosItems[index].nombre,
          cantidad: entry.value,
          fecha: DateTime.now(),
          nota: 'Venta en carrito',
        ));
      }
    }

    await DataManager.guardarInventario(todosLosItems);

    // Guardar movimientos
    final movsExistentes = await DataManager.cargarMovimientos();
    await DataManager.guardarMovimientos([...movsExistentes, ...nuevosMovs]);

    if (mounted) {
      setState(() {
        _carrito.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Venta realizada con éxito'), backgroundColor: Colors.green),
      );
      _cargarDatos(); // Recargar para actualizar el stock en pantalla
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _items.where((i) => i.nombre.toLowerCase().contains(_busqueda.toLowerCase())).toList();

    return Scaffold(
      body: Column(
        children: [
          // Buscador
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar producto para vender...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),

          // Lista de productos
          Expanded(
            child: filtrados.isEmpty
                ? const Center(child: Text('No hay productos disponibles', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              itemCount: filtrados.length,
              itemBuilder: (ctx, i) {
                final item = filtrados[i];
                final enCarrito = _carrito[item.sku] ?? 0;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    title: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Stock: ${item.cantidad} | PVP: $_moneda${item.precioVenta.toStringAsFixed(2)}'),
                    trailing: enCarrito > 0
                        ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.remove_circle, color: Colors.red), onPressed: () => _quitarDelCarrito(item)),
                        Text('$enCarrito', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        IconButton(icon: const Icon(Icons.add_circle, color: Colors.green), onPressed: () => _agregarAlCarrito(item)),
                      ],
                    )
                        : IconButton(
                      icon: const Icon(Icons.add_shopping_cart, color: Colors.teal),
                      onPressed: () => _agregarAlCarrito(item),
                    ),
                    onTap: () => _agregarAlCarrito(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // El carrito flotante en la parte de abajo
      bottomNavigationBar: _totalItems == 0
          ? null
          : Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$_totalItems ítem(s)', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    Text('Total: $_moneda${_totalVenta.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _cobrarVenta,
                icon: const Icon(Icons.point_of_sale),
                label: const Text('Cobrar Venta'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}