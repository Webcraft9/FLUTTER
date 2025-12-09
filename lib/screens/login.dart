import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> loginUser() async {
    const adminEmail = 'admin@qlocura.com';
    const adminPassword = 'admin123';

    // Login para administrador con credenciales predefinidas
    if (emailController.text == adminEmail &&
        passwordController.text == adminPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', 'admin_token');
      await prefs.setInt('usuarioId', 0);
      await prefs.setString('rol', 'ADMINISTRADOR');

      debugPrint(
        '✅ Inicio de sesión como ADMINISTRADOR con credenciales hardcodeadas',
      );
      Navigator.pushReplacementNamed(context, '/admin');
      return;
    }
    // Esto es fuera del bloque de admin
    try {
      final response = await http.post(
        Uri.parse('https://plan-mejora.onrender.com/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': emailController.text.trim(),
          'contrasena': passwordController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final responseJson = jsonDecode(response.body);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', responseJson['token']);
        await prefs.setInt(
          'usuarioId',
          responseJson['user_id'],
        ); // <- importante
        await prefs.setString('rol', responseJson['rol']);

        debugPrint(
          '✅ Login correcto como CLIENTE con ID: ${responseJson['user_id']}',
        );
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        final error = jsonDecode(response.body)['error'] ?? 'Error desconocido';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (e) {
      print('Error de login: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error al iniciar sesión')));
    }

    // Login normal para otros roles
    try {
      final response = await http.post(
        Uri.parse('https://plan-mejora.onrender.com/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text,
          'contrasena': passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);
      debugPrint("🟡 Datos recibidos del backend: $data");

      if (response.statusCode == 200) {
        final token = data['token'];
        final rol = data['rol'];

        if (rol == null || rol.toString().isEmpty) {
          Fluttertoast.showToast(
            msg: "Rol no asignado al usuario.",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
          );
          return;
        }

        final payload = jsonDecode(
          utf8.decode(
            base64Url.decode(base64Url.normalize(token.split('.')[1])),
          ),
        );
        final usuarioId = int.tryParse(payload['sub'] ?? '');

        if (usuarioId == null) {
          debugPrint("❌ usuarioId inválido: $payload");
          Fluttertoast.showToast(
            msg: "Error inesperado: usuarioId inválido.",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
          );
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setInt('usuarioId', usuarioId);
        await prefs.setString('rol', rol.toString().toUpperCase());

        debugPrint(
          '✅ Login exitoso → rol: $rol, token: $token, usuarioId: $usuarioId',
        );

        switch (rol.toString().toUpperCase()) {
          case 'ADMINISTRADOR':
            Navigator.pushReplacementNamed(context, '/admin');
            break;
          case 'DOMICILIARIO':
            Navigator.pushReplacementNamed(context, '/domiciliario');
            break;
          case 'CLIENTE':
            Navigator.pushReplacementNamed(context, '/cliente');
            break;
          default:
            Fluttertoast.showToast(
              msg: "Rol no reconocido: $rol",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.CENTER,
            );
        }
      } else {
        debugPrint('Error login: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error: ${data['mensaje'] ?? 'Credenciales incorrectas'}",
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Excepción login: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al conectar con el servidor: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: buildForm(
        context: context,
        title: "Iniciar Sesión",
        fields: [
          buildTextField(emailController, "Correo electrónico"),
          buildTextField(passwordController, "Contraseña", obscure: true),
        ],
        buttonText: "Iniciar Sesión",
        onPressed: loginUser,
        switchText: "¿No tienes cuenta? Regístrate",
        switchScreen: const RegisterScreen(),
      ),
    );
  }

  Widget buildForm({
    required BuildContext context,
    required String title,
    required List<Widget> fields,
    required String buttonText,
    required VoidCallback onPressed,
    required String switchText,
    required Widget switchScreen,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade900, Colors.orange.shade600],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          width: 350,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 20),
                ...fields,
                ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => switchScreen),
                    );
                  },
                  child: Text(
                    switchText,
                    style: TextStyle(color: Colors.orange.shade800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
    TextEditingController controller,
    String label, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
