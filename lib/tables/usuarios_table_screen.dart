import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Usuario {
  int id;
  String nombre;
  String email;
  String rol; // ahora se espera que sea el NOMBRE del rol

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      rol: json['rol']?.toString() ?? 'Cliente',
    );
  }
}

class UsuariosTableScreen extends StatefulWidget {
  final String? role;

  const UsuariosTableScreen({Key? key, this.role}) : super(key: key);

  @override
  _UsuariosTableScreenState createState() => _UsuariosTableScreenState();
}

class _UsuariosTableScreenState extends State<UsuariosTableScreen> {
  List<Usuario> usuarios = [];

  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _contrasenaController = TextEditingController();
  String _rolSeleccionado = 'Cliente';
  int? _editandoId;

  final Map<String, int> rolesMap = {'Cliente': 1, 'Domiciliario': 2};

  @override
  void initState() {
    super.initState();
    obtenerUsuarios();
  }

  Future<void> obtenerUsuarios() async {
    try {
      Uri url =
          widget.role == null
              ? Uri.parse('https://plan-mejora.onrender.com/usuarios')
              : Uri.parse(
                'https://plan-mejora.onrender.com/usuarios/${widget.role}',
              );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          usuarios = data.map((json) => Usuario.fromJson(json)).toList();
        });
      } else {
        debugPrint('Error al obtener usuarios: ${response.body}');
      }
    } catch (e) {
      debugPrint('Excepción al obtener usuarios: $e');
    }
  }

  Future<void> guardarUsuario() async {
    if (_nombreController.text.isEmpty ||
        _emailController.text.isEmpty ||
        (_editandoId == null && _contrasenaController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos obligatorios')),
      );
      return;
    }

    final usuario = {
      'nombre': _nombreController.text,
      'email': _emailController.text,
      'rol_id': rolesMap[_rolSeleccionado]?.toString(),
      if (_editandoId != null) 'id': _editandoId,
      if (_editandoId == null) 'contrasena': _contrasenaController.text,
    };

    final url = Uri.parse('https://plan-mejora.onrender.com/usuarios');
    final response =
        _editandoId == null
            ? await http.post(
              url,
              body: json.encode(usuario),
              headers: {'Content-Type': 'application/json'},
            )
            : await http.put(
              url,
              body: json.encode(usuario),
              headers: {'Content-Type': 'application/json'},
            );

    if (response.statusCode == 200 || response.statusCode == 201) {
      limpiarFormulario();
      obtenerUsuarios();
    } else {
      debugPrint('Error al guardar usuario: ${response.body}');
    }
  }

  Future<void> eliminarUsuario(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('https://plan-mejora.onrender.com/usuarios'),
        body: json.encode({'id': id}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        obtenerUsuarios();
      } else {
        debugPrint('Error al eliminar usuario: ${response.body}');
      }
    } catch (e) {
      debugPrint('Excepción al eliminar usuario: $e');
    }
  }

  void limpiarFormulario() {
    _nombreController.clear();
    _emailController.clear();
    _contrasenaController.clear();
    _rolSeleccionado = 'Cliente';
    _editandoId = null;
  }

  void cargarParaEditar(Usuario usuario) {
    setState(() {
      _editandoId = usuario.id;
      _nombreController.text = usuario.nombre;
      _emailController.text = usuario.email;
      _contrasenaController.clear();

      // Usa el rol directamente como string
      _rolSeleccionado = rolesMap.keys.firstWhere(
        (k) => k == usuario.rol,
        orElse: () => 'Cliente',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              '../assets/img/LOGO.png', // Asegúrate de tener esta imagen en tu carpeta assets
              height: 30, // Puedes ajustar este tamaño según necesites
            ),
            const SizedBox(width: 10), // Espacio entre la imagen y el texto
            const Text("Q'Locura / Gestión de Usuarios"),
          ],
        ),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              child: Column(
                children: [
                  _buildInputField(_nombreController, 'Nombre'),
                  _buildInputField(_emailController, 'Email'),
                  if (_editandoId == null)
                    _buildInputField(
                      _contrasenaController,
                      'Contraseña',
                      obscure: true,
                    ),
                  DropdownButtonFormField<String>(
                    dropdownColor: Colors.grey[900],
                    value: _rolSeleccionado,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Rol',
                      labelStyle: TextStyle(color: Colors.white),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                    ),
                    items:
                        rolesMap.keys
                            .map(
                              (rol) => DropdownMenuItem(
                                value: rol,
                                child: Text(rol),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _rolSeleccionado = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: guardarUsuario,
                    child: Text(
                      _editandoId == null
                          ? 'Agregar Usuario'
                          : 'Actualizar Usuario',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.orange),
            Expanded(
              child: ListView.builder(
                itemCount: usuarios.length,
                itemBuilder: (context, index) {
                  final usuario = usuarios[index];

                  return Card(
                    color: Colors.grey[900],
                    child: ListTile(
                      title: Text(
                        '${usuario.nombre} (${usuario.rol})',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        usuario.email,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => cargarParaEditar(usuario),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => eliminarUsuario(usuario.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label, {
    bool obscure = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.orange),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.orangeAccent),
        ),
      ),
    );
  }
}
