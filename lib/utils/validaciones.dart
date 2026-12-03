class Validaciones {
  static String? enteroPositivo(String? v) {
    if (v == null || v.trim().isEmpty) return 'Este campo es obligatorio';
    if (!RegExp(r'^\d+$').hasMatch(v.trim())) return 'Solo números enteros';
    final n = int.tryParse(v);
    if (n == null || n <= 0) return 'Debe ser mayor a 0';
    return null;
  }

  static String? decimalPositivo(String? v) {
    if (v == null || v.trim().isEmpty) return 'Este campo es obligatorio';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(v.trim())) return 'Solo números (ej: 10.50)';
    final d = double.tryParse(v);
    if (d == null || d <= 0) return 'Debe ser mayor a 0';
    return null;
  }

  static String? textoObligatorio(String? v) {
    if (v == null || v.trim().isEmpty) return 'Este campo es obligatorio';
    if (v.trim().length < 2) return 'Mínimo 2 caracteres';
    return null;
  }
}