import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'main_menu.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});
  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final TextEditingController userController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  String errorMensaje = '';

  // 🔒 Variables para el bloqueo
  int _intentosFallidos = 0;
  bool _bloqueado = false;
  int _segundosRestantes = 0;
  Timer? _timer;

  // Variables para mostrar/ocultar contraseña
  bool _obscurePassword = true;

  @override
  void dispose() {
    _timer?.cancel();
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  void _iniciarBloqueo() {
    setState(() {
      _bloqueado = true;
      _segundosRestantes = 10;
      errorMensaje = 'Demasiados intentos fallidos. Espera 10 segundos.';
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() {
        _segundosRestantes--;
        if (_segundosRestantes <= 0) {
          timer.cancel();
          _bloqueado = false;
          _intentosFallidos = 0;
          errorMensaje = '';
        } else {
          errorMensaje = 'Cuenta bloqueada. Espera $_segundosRestantes segundos...';
        }
      });
    });
  }

  Future<void> iniciarSesion() async {
    if (_bloqueado) return;
    final user = userController.text.trim();
    final pass = passController.text.trim();

    if (user == 'admin' && pass == '1234') {
      _intentosFallidos = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainMenu()));
      }
    } else {
      _intentosFallidos++;
      setState(() {
        if (_intentosFallidos >= 2) {
          _iniciarBloqueo();
        } else {
          errorMensaje = 'Usuario o contraseña incorrectos (Intento $_intentosFallidos de 2)';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Quitamos el AppBar para que se vea más limpio
      body: Container(
        // Fondo con gradiente teal
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF004D40), Colors.teal], // Verde oscuro a teal
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono principal con fondo blanco
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.inventory_2, size: 60, color: Colors.teal),
                ),
                const SizedBox(height: 30),

                // Tarjeta blanca flotante para el formulario
                Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Text(
                          'Bienvenido',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Ingresa a tu Gestión de Inventario',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 30),

                        // Campo de Usuario
                        TextField(
                          controller: userController,
                          enabled: !_bloqueado,
                          decoration: InputDecoration(
                            labelText: 'Usuario',
                            prefixIcon: const Icon(Icons.person, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                        ),
                        const SizedBox(height: 15),

                        // Campo de Contraseña
                        TextField(
                          controller: passController,
                          enabled: !_bloqueado,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock, color: Colors.teal),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                        ),

                        // Mensaje de error / bloqueo
                        if (errorMensaje.isNotEmpty) ...[
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _bloqueado ? Colors.orange[50] : Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _bloqueado ? Colors.orange : Colors.red),
                            ),
                            child: Row(
                              children: [
                                Icon(_bloqueado ? Icons.lock : Icons.error, color: _bloqueado ? Colors.orange : Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    errorMensaje,
                                    style: TextStyle(
                                      color: _bloqueado ? Colors.orange[900] : Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 25),

                        // Botón de Entrar
                        ElevatedButton(
                          onPressed: _bloqueado ? null : iniciarSesion,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 55),
                            backgroundColor: _bloqueado ? Colors.grey : Colors.teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5,
                          ),
                          child: Text(
                            _bloqueado ? 'Bloqueado ($_segundosRestantes s)' : 'Iniciar Sesión',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Use: admin / 1234',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}