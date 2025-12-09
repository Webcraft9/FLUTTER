import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductosAdmin extends StatefulWidget {
  @override
  _ProductosAdminState createState() => _ProductosAdminState();
}

class _ProductosAdminState extends State<ProductosAdmin> {
  List productos = [];
  Map<String, dynamic> formularioProducto = {
    "nombre": "",
    "precio": "",
    "categoria": "",
    "foto_url": "",
    "id": null,
  };

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final TextEditingController fotoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    obtenerProductos();
  }

  @override
  void dispose() {
    nombreController.dispose();
    precioController.dispose();
    fotoController.dispose();
    super.dispose();
  }

  Future<void> obtenerProductos() async {
    try {
      final respuesta = await http.get(
        Uri.parse('https://plan-mejora.onrender.com/productos'),
      );

      if (respuesta.statusCode == 200) {
        setState(() {
          productos = json.decode(respuesta.body);
        });
      } else {
        throw Exception('Error al cargar productos: ${respuesta.statusCode}');
      }
    } catch (e) {
      print("Error al obtener productos: $e");
    }
  }

  Future<void> manejarEnvio() async {
    try {
      final bool esEdicion = formularioProducto['id'] != null;
      final url = Uri.parse('https://plan-mejora.onrender.com/productos');
      final metodo = esEdicion ? 'PUT' : 'POST';

      final productoFormateado = {
        "id": formularioProducto['id'],
        "nombre": formularioProducto['nombre'],
        "precio": double.tryParse(formularioProducto['precio']) ?? 0.0,
        "categoria": formularioProducto['categoria'],
        "foto_url": formularioProducto['foto_url'],
      };

      final response =
          await (metodo == 'POST'
              ? http.post(
                url,
                headers: {"Content-Type": "application/json"},
                body: json.encode(productoFormateado),
              )
              : http.put(
                url,
                headers: {"Content-Type": "application/json"},
                body: json.encode(productoFormateado),
              ));

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          formularioProducto = {
            "nombre": "",
            "precio": "",
            "categoria": "",
            "foto_url": "",
            "id": null,
          };
          nombreController.clear();
          precioController.clear();
          fotoController.clear();
        });
        obtenerProductos();
      } else {
        throw Exception('Error al guardar producto: ${response.body}');
      }
    } catch (e) {
      print("Error al enviar formulario: $e");
    }
  }

  void manejarEdicion(Map<String, dynamic> producto) {
    setState(() {
      formularioProducto = {
        "id": producto['id'],
        "nombre": producto['nombre'],
        "precio": producto['precio'].toString(),
        "categoria": producto['categoria'],
        "foto_url": producto['foto_url'] ?? '',
      };
      nombreController.text = producto['nombre'];
      precioController.text = producto['precio'].toString();
      fotoController.text = producto['foto_url'] ?? '';
    });
  }

  Future<void> manejarEliminacion(int idProducto) async {
    try {
      final response = await http.delete(
        Uri.parse('https://plan-mejora.onrender.com/productos?id=$idProducto'),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        obtenerProductos();
      } else {
        throw Exception('Error al eliminar producto: ${response.statusCode}');
      }
    } catch (e) {
      print("Error al eliminar producto: $e");
    }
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
            const Text("Q'Locura / Gestión de Productos"),
          ],
        ),
        iconTheme: IconThemeData(color: Colors.black),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextField(
              "Nombre",
              nombreController,
              (value) => formularioProducto['nombre'] = value,
            ),
            _buildTextField(
              "Precio",
              precioController,
              (value) => formularioProducto['precio'] = value,
              keyboardType: TextInputType.number,
            ),
            DropdownButton<String>(
              dropdownColor: Colors.grey[900],
              value:
                  formularioProducto['categoria'].isNotEmpty
                      ? formularioProducto['categoria']
                      : null,
              hint: Text(
                'Selecciona una categoría',
                style: TextStyle(color: Colors.orangeAccent),
              ),
              onChanged: (String? newValue) {
                setState(() {
                  formularioProducto['categoria'] = newValue ?? '';
                });
              },
              items:
                  <String>['Bebida', 'Comida Rápida']
                      .map(
                        (String value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            value,
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
            ),
            _buildTextField(
              "URL de la foto",
              fotoController,
              (value) => formularioProducto['foto_url'] = value,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.black,
              ),
              onPressed: manejarEnvio,
              child: Text(
                formularioProducto['id'] != null ? 'Actualizar' : 'Crear',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: productos.length,
                itemBuilder: (context, index) {
                  var prod = productos[index];
                  return Card(
                    color: Colors.grey[900],
                    child: ListTile(
                      leading:
                          prod['foto_url'] != null &&
                                  prod['foto_url'].isNotEmpty
                              ? Image.network(
                                prod['foto_url'],
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                              : Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey,
                              ),
                      title: Text(
                        prod['nombre'],
                        style: TextStyle(color: Colors.orangeAccent),
                      ),
                      subtitle: Text(
                        '\$${prod['precio']} - ${prod['categoria']}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orangeAccent),
                            onPressed: () => manejarEdicion(prod),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => manejarEliminacion(prod['id']),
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

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    Function(String) onChanged, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.orangeAccent),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.orangeAccent),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.orange, width: 2.0),
        ),
      ),
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
    );
  }
}
