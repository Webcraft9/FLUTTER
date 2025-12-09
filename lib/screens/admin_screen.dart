import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:proyecto/screens/login.dart';
import '../tables/usuarios_table_screen.dart';
import '../tables/reporte.dart';
import '../tables/productosAdmin.dart';
import '../tables/tablapedidos.dart';

final Map<String, dynamic> adminInfo = {
  'nombre': 'Admin Principal',
  'correo': 'admin@qlocura.com',
};

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<Usuario>> fetchUsersByRole(String? role) async {
    final token = await getToken();
    final url =
        role != null
            ? Uri.parse('https://plan-mejora.onrender.com/usuarios/$role')
            : Uri.parse('https://plan-mejora.onrender.com/usuarios');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Usuario.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar usuarios');
    }
  }

  void _cerrarSesion(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _mostrarPerfil(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 60,
                color: Colors.orange,
              ),
              Text(
                adminInfo['nombre'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Correo: ${adminInfo['correo']}",
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _cerrarSesion(context),
                icon: const Icon(Icons.logout),
                label: const Text("Cerrar sesión"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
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
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Row(
          children: [
            Image.asset(
              '../assets/img/LOGO.png', // Asegúrate de tener esta imagen en tu carpeta assets
              height: 30, // Puedes ajustar este tamaño según necesites
            ),
            const SizedBox(width: 10), // Espacio entre la imagen y el texto
            const Text("Q'Locura / Panel Administrador"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () => _mostrarPerfil(context),
          ),
        ],
      ),
      body: Center(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Administrar Secciones",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 30),
              _adminButton(context, "Administrar Usuarios", null),
              const SizedBox(height: 15),
              _adminButton(context, "Administrar Reportes", 'REPORTE'),
              const SizedBox(height: 15),
              _adminButton(context, "Administrar Pedidos", 'PEDIDO'),
              const SizedBox(height: 15),
              _adminButton(context, "Administrar Productos", 'PRODUCTO'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _adminButton(BuildContext context, String text, String? role) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Widget nextScreen;
          switch (role) {
            case 'REPORTE':
              nextScreen = ReporteScreen();
              break;
            case 'PEDIDO':
              nextScreen = PedidoApp();
              break;
            case 'PRODUCTO':
              nextScreen = ProductosAdmin();
              break;
            default:
              nextScreen = UsuariosTableScreen(role: role);
          }

          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => nextScreen),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}
