import 'package:shared_preferences/shared_preferences.dart';
import '../models/item.dart';
import '../models/movimiento.dart';

class DataManager {
  static Future<List<Item>> cargarInventario() async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList('inventario') ?? [];
    return lista.map((e) => Item.deserializar(e)).toList();
  }

  static Future<void> guardarInventario(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('inventario', items.map((e) => e.serializar()).toList());
  }

  static Future<List<Movimiento>> cargarMovimientos() async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList('movimientos') ?? [];
    return lista.map((e) => Movimiento.deserializar(e)).toList();
  }

  static Future<void> guardarMovimientos(List<Movimiento> movs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('movimientos', movs.map((e) => e.serializar()).toList());
  }

  static Future<Map<String, String>> cargarPerfilTienda() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nombre': prefs.getString('tienda_nombre') ?? 'Mi Tienda',
      'direccion': prefs.getString('tienda_direccion') ?? '',
      'telefono': prefs.getString('tienda_telefono') ?? '',
      'email': prefs.getString('tienda_email') ?? '',
      'moneda': prefs.getString('tienda_moneda') ?? 'Q',
    };
  }

  static Future<void> guardarPerfilTienda(String nombre, String direccion, String telefono, String email, String moneda) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tienda_nombre', nombre);
    await prefs.setString('tienda_direccion', direccion);
    await prefs.setString('tienda_telefono', telefono);
    await prefs.setString('tienda_email', email);
    await prefs.setString('tienda_moneda', moneda);
  }
}