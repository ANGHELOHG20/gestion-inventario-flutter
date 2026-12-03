class Movimiento {
  String tipo; // 'INGRESO' o 'SALIDA'
  String sku;
  String nombreProducto;
  int cantidad;
  DateTime fecha;
  String nota;

  Movimiento({
    required this.tipo,
    required this.sku,
    required this.nombreProducto,
    required this.cantidad,
    required this.fecha,
    required this.nota,
  });

  String serializar() {
    return '$tipo|$sku|$nombreProducto|$cantidad|${fecha.toIso8601String()}|$nota';
  }

  static Movimiento deserializar(String data) {
    final p = data.split('|');
    return Movimiento(
      tipo: p[0],
      sku: p[1],
      nombreProducto: p[2],
      cantidad: int.parse(p[3]),
      fecha: DateTime.parse(p[4]),
      nota: p.length > 5 ? p[5] : '',
    );
  }
}