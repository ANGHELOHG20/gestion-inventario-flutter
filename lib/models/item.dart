class Item {
  String sku;
  String nombre;
  String categoria;
  int cantidad;
  String descripcion;
  double costoUnitario;
  double precioVenta;

  Item({
    required this.sku,
    required this.nombre,
    required this.categoria,
    required this.cantidad,
    required this.descripcion,
    required this.costoUnitario,
    required this.precioVenta,
  });

  String serializar() {
    return '$sku|$nombre|$categoria|$cantidad|$descripcion|$costoUnitario|$precioVenta';
  }

  static Item deserializar(String data) {
    final p = data.split('|');
    return Item(
      sku: p[0],
      nombre: p[1],
      categoria: p.length > 2 ? p[2] : 'General',
      cantidad: int.parse(p[3]),
      descripcion: p.length > 4 ? p[4] : '',
      costoUnitario: p.length > 5 ? double.tryParse(p[5]) ?? 0 : 0,
      precioVenta: p.length > 6 ? double.tryParse(p[6]) ?? 0 : 0,
    );
  }
}