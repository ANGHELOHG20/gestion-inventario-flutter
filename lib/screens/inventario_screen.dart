import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/data_manager.dart';
import '../utils/validaciones.dart';

class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});
  @override
  State<PantallaInventario> createState() => _PantallaInventarioState();
}

class _PantallaInventarioState extends State<PantallaInventario> {
  List<Item> inventario = [];
  String busqueda = '';
  String filtroCategoria = 'Todas';
  String _moneda = 'Q';

  final TextEditingController skuController = TextEditingController();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController categoriaController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController costoController = TextEditingController();
  final TextEditingController precioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    final items = await DataManager.cargarInventario();
    final perfil = await DataManager.cargarPerfilTienda();
    if (mounted) {
      setState(() {
        inventario = items;
        _moneda = perfil['moneda']!;
      });
    }
  }

  Future<void> _guardar() async {
    await DataManager.guardarInventario(inventario);
  }

  void _mostrarFormularioAgregar({Item? itemExistente}) {
    final isEdit = itemExistente != null;
    if (isEdit) {
      skuController.text = itemExistente.sku;
      nombreController.text = itemExistente.nombre;
      categoriaController.text = itemExistente.categoria;
      cantidadController.text = itemExistente.cantidad.toString();
      descController.text = itemExistente.descripcion;
      costoController.text = itemExistente.costoUnitario.toString();
      precioController.text = itemExistente.precioVenta.toString();
    } else {
      skuController.clear(); nombreController.clear(); categoriaController.clear();
      cantidadController.clear(); descController.clear(); costoController.clear(); precioController.clear();
    }

    showDialog(
      context: context,
      builder: (ctx) {
        final formKey = GlobalKey<FormState>();
        return AlertDialog(
          title: Text(isEdit ? 'Editar Producto' : 'Agregar Producto'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: skuController, decoration: const InputDecoration(labelText: 'SKU / Código *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.textoObligatorio),
                  const SizedBox(height: 8),
                  TextFormField(controller: nombreController, decoration: const InputDecoration(labelText: 'Nombre del producto *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.textoObligatorio),
                  const SizedBox(height: 8),
                  TextFormField(controller: categoriaController, decoration: const InputDecoration(labelText: 'Categoría *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.textoObligatorio),
                  const SizedBox(height: 8),
                  TextFormField(controller: cantidadController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cantidad *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.enteroPositivo),
                  const SizedBox(height: 8),
                  TextFormField(controller: costoController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Costo unitario *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.decimalPositivo),
                  const SizedBox(height: 8),
                  TextFormField(controller: precioController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Precio de venta *', border: OutlineInputBorder(), isDense: true), validator: Validaciones.decimalPositivo),
                  const SizedBox(height: 8),
                  TextFormField(controller: descController, decoration: const InputDecoration(labelText: 'Descripción (opcional)', border: OutlineInputBorder(), isDense: true)),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final sku = skuController.text.trim();
                final nombre = nombreController.text.trim();
                final cat = categoriaController.text.trim();
                final cant = int.parse(cantidadController.text.trim());
                final costo = double.parse(costoController.text.trim());
                final precio = double.parse(precioController.text.trim());
                if (precio < costo) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El precio de venta no puede ser menor al costo'), backgroundColor: Colors.orange));
                  return;
                }
                final existeSku = inventario.any((i) => i.sku == sku && i != itemExistente);
                if (existeSku) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Ese SKU ya existe'), backgroundColor: Colors.red));
                  return;
                }
                final nuevo = Item(sku: sku, nombre: nombre, categoria: cat, cantidad: cant, descripcion: descController.text.trim(), costoUnitario: costo, precioVenta: precio);
                setState(() {
                  if (isEdit) { inventario[inventario.indexOf(itemExistente)] = nuevo; } else { inventario.add(nuevo); }
                });
                await _guardar();
                if (mounted) Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? '✅ Producto actualizado' : '✅ Producto agregado'), backgroundColor: Colors.green));
              },
              child: Text(isEdit ? 'Guardar' : 'Agregar'),
            ),
          ],
        );
      },
    );
  }

  void _eliminarItem(Item item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar producto?'),
        content: Text('¿Seguro que quieres eliminar "${item.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              setState(() => inventario.remove(item));
              await _guardar();
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<String> get _categorias {
    final cats = inventario.map((i) => i.categoria).toSet().toList()..sort();
    return ['Todas', ...cats];
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = inventario.where((i) {
      final coincideBusqueda = i.nombre.toLowerCase().contains(busqueda.toLowerCase()) || i.sku.toLowerCase().contains(busqueda.toLowerCase());
      final coincideCategoria = filtroCategoria == 'Todas' || i.categoria == filtroCategoria;
      return coincideBusqueda && coincideCategoria;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: 'Buscar por nombre o SKU...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder(), isDense: true),
                    onChanged: (v) => setState(() => busqueda = v),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: filtroCategoria,
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => filtroCategoria = v!),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtrados.isEmpty
                ? const Center(child: Text('No hay productos', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              itemCount: filtrados.length,
              itemBuilder: (ctx, i) {
                final item = filtrados[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Colors.teal, child: Text(item.nombre.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white))),
                    title: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SKU: ${item.sku} | Cat: ${item.categoria}'),
                        Text('Stock: ${item.cantidad} | Costo: $_moneda${item.costoUnitario.toStringAsFixed(2)} | PVP: $_moneda${item.precioVenta.toStringAsFixed(2)}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarFormularioAgregar(itemExistente: item)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _eliminarItem(item)),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        onPressed: () => _mostrarFormularioAgregar(),
      ),
    );
  }
}