import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/movimiento.dart';
import '../services/data_manager.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Item> _items = [];
  List<Movimiento> _movs = [];
  String _moneda = 'Q';
  Map<String, String> _perfil = {};

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    final items = await DataManager.cargarInventario();
    final movs = await DataManager.cargarMovimientos();
    final perfil = await DataManager.cargarPerfilTienda();
    if (mounted) {
      setState(() {
        _items = items;
        _movs = movs;
        _moneda = perfil['moneda']!;
        _perfil = perfil;
      });
    }
  }

  double get _valorTotalInventario => _items.fold(0.0, (s, i) => s + (i.costoUnitario * i.cantidad));
  double get _valorVentaInventario => _items.fold(0.0, (s, i) => s + (i.precioVenta * i.cantidad));
  int get _totalProductos => _items.length;
  int get _totalUnidades => _items.fold(0, (s, i) => s + i.cantidad);
  double get _gananciaPotencial => _valorVentaInventario - _valorTotalInventario;
  List<Item> get _bajoStock => _items.where((i) => i.cantidad > 0 && i.cantidad <= 5).toList();
  List<Item> get _agotados => _items.where((i) => i.cantidad == 0).toList();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _cargarTodo,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            elevation: 3, color: Colors.teal[50],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.teal, width: 1)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.storefront, color: Colors.white)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_perfil['nombre'] ?? 'Mi Tienda', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                            const Text('Perfil de la Tienda', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if ((_perfil['direccion'] ?? '').isNotEmpty || (_perfil['telefono'] ?? '').isNotEmpty || (_perfil['email'] ?? '').isNotEmpty) ...[
                    const Divider(height: 16),
                    if ((_perfil['direccion'] ?? '').isNotEmpty)
                      Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.teal), const SizedBox(width: 8), Expanded(child: Text(_perfil['direccion']!, style: const TextStyle(fontSize: 13)))])),
                    if ((_perfil['telefono'] ?? '').isNotEmpty)
                      Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.phone, size: 16, color: Colors.teal), const SizedBox(width: 8), Text(_perfil['telefono']!, style: const TextStyle(fontSize: 13))])),
                    if ((_perfil['email'] ?? '').isNotEmpty)
                      Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.email, size: 16, color: Colors.teal), const SizedBox(width: 8), Expanded(child: Text(_perfil['email']!, style: const TextStyle(fontSize: 13)))])),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.teal, Colors.tealAccent]), borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                const Text('Valor Total del Inventario', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text('$_moneda ${_valorTotalInventario.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Precio de venta: $_moneda ${_valorVentaInventario.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.6,
            children: [
              _statCard(Icons.inventory_2, 'Productos', '$_totalProductos', Colors.teal),
              _statCard(Icons.widgets, 'Unidades', '$_totalUnidades', Colors.blue),
              _statCard(Icons.trending_up, 'Ganancia Pot.', '$_moneda ${_gananciaPotencial.toStringAsFixed(2)}', Colors.green),
              _statCard(Icons.swap_horiz, 'Movimientos', '${_movs.length}', Colors.orange),
              _statCard(Icons.attach_money, 'Ventas Hoy', '$_moneda ${_ventasHoy.toStringAsFixed(2)}', Colors.purple),
            ],
          ),
          // GRÁFICO DE CATEGORÍAS
          _graficoCategorias(),
          const SizedBox(height: 16),
          const Text('⚠️ Alertas de Inventario', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_agotados.isNotEmpty) Card(color: Colors.red[50], child: ListTile(leading: const Icon(Icons.error, color: Colors.red), title: Text('${_agotados.length} producto(s) agotado(s)'), subtitle: Text(_agotados.map((e) => e.nombre).take(3).join(', ')))),
          if (_bajoStock.isNotEmpty) Card(color: Colors.orange[50], child: ListTile(leading: const Icon(Icons.warning, color: Colors.orange), title: Text('${_bajoStock.length} producto(s) con bajo stock'), subtitle: Text(_bajoStock.map((e) => '${e.nombre} (${e.cantidad})').take(3).join(', ')))),
          if (_agotados.isEmpty && _bajoStock.isEmpty) const Card(child: ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Todo el inventario está en buen estado'))),
          const SizedBox(height: 16),
          const Text('📋 Últimos Movimientos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_movs.isEmpty) const Card(child: ListTile(title: Text('No hay movimientos registrados')))
          else ..._movs.reversed.take(5).map((m) => Card(
            child: ListTile(
              leading: Icon(m.tipo == 'INGRESO' ? Icons.arrow_downward : Icons.arrow_upward, color: m.tipo == 'INGRESO' ? Colors.green : Colors.red),
              title: Text('${m.tipo}: ${m.nombreProducto}'),
              subtitle: Text('Cant: ${m.cantidad} - ${m.fecha.day}/${m.fecha.month}/${m.fecha.year}'),
            ),
          )),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  // 📈 GRÁFICO DE BARRAS POR CATEGORÍA (DESPLAZABLE)
  Widget _graficoCategorias() {
    if (_items.isEmpty) return const SizedBox();

    // 1. Agrupar el valor del inventario por categoría
    Map<String, double> valoresPorCategoria = {};
    for (var item in _items) {
      final valorTotal = item.costoUnitario * item.cantidad;
      valoresPorCategoria[item.categoria] = (valoresPorCategoria[item.categoria] ?? 0) + valorTotal;
    }

    // 2. Ordenar TODAS las categorías (sin límite de 5)
    final categoriasOrdenadas = valoresPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategorias = categoriasOrdenadas;

    // Encontrar el valor máximo para escalar el gráfico
    double maxY = 0;
    for (var cat in topCategorias) {
      if (cat.value > maxY) maxY = cat.value;
    }

    // Calculamos el ancho (minimo 300 para pantallas pequeñas, y 60px por cada categoría)
    double anchoCalculado = topCategorias.length * 60.0;
    double anchoFinal = anchoCalculado < 300 ? 300 : anchoCalculado;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📊 Valor Invertido por Categoría',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: anchoFinal,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY * 1.5,
                      barTouchData: BarTouchData(
                        handleBuiltInTouches: true, //
                        touchExtraThreshold: const EdgeInsets.all(20),
                        allowTouchBarBackDraw: true,
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => Colors.teal,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '$_moneda ${rod.toY.toStringAsFixed(0)}\n',
                              const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                              children: [
                                TextSpan(
                                  text: topCategorias[group.x].key,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= topCategorias.length) {
                                return const SizedBox();
                              }
                              final cat = topCategorias[value.toInt()].key;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  cat.length > 6 ? cat.substring(0, 5) + '..' : cat,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(topCategorias.length, (index) {
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: topCategorias[index].value,
                              color: Colors.teal,
                              // Ancho dinámico: si hay muchas, se hacen más delgadas
                              width: topCategorias.length > 5 ? 16 : 24,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(6),
                                topRight: Radius.circular(6),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // 💰 CALCULAR VENTAS DEL DÍA
  double get _ventasHoy {
    final hoy = DateTime.now();
    double total = 0;

    for (var m in _movs) {
      // Verificamos que sea SALIDA y que sea del mismo día, mes y año
      if (m.tipo == 'SALIDA' &&
          m.fecha.day == hoy.day &&
          m.fecha.month == hoy.month &&
          m.fecha.year == hoy.year) {

        // Buscamos el producto para sacar su precio de venta actual
        final item = _items.firstWhere(
                (i) => i.sku == m.sku,
            orElse: () => Item(sku: '', nombre: '', categoria: '', cantidad: 0, descripcion: '', costoUnitario: 0, precioVenta: 0)
        );

        total += (item.precioVenta * m.cantidad);
      }
    }
    return total;
  }
}