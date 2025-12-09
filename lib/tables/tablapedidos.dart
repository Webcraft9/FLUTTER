import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const Color appBarColor = Color(0xFFFFA500);
const Color cardColor = Color(0xFF2D2D2D);
const Color editIconColor = Color(0xFF00C853);
const Color deleteIconColor = Color(0xFFFF1744);
const Color textColor = Colors.white70;

class PedidoApp extends StatefulWidget {
  @override
  _PedidoAppState createState() => _PedidoAppState();
}

class _PedidoAppState extends State<PedidoApp> {
  List pedidos = [];
  List productos = [];
  List usuarios = [];
  List domiciliarios = [];

  Map<String, dynamic>? pedidoEdicion;
  bool isCreating = false;
  String? token;

  @override
  void initState() {
    super.initState();
    loadTokenAndData();
  }

  Future<void> loadTokenAndData() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    if (token != null) {
      await Future.wait([fetchPedidos(), fetchProductos(), fetchUsuarios()]);
    }
  }

  Future<Map<String, String>> get headers async => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<void> fetchPedidos() async {
    final res = await http.get(
      Uri.parse('https://plan-mejora.onrender.com/pedidos'),
      headers: await headers,
    );
    if (res.statusCode == 200) {
      setState(() {
        pedidos = jsonDecode(res.body);
      });
    }
  }

  Future<void> fetchProductos() async {
    final res = await http.get(
      Uri.parse('https://plan-mejora.onrender.com/productos'),
      headers: await headers,
    );
    if (res.statusCode == 200) {
      setState(() {
        productos = jsonDecode(res.body);
      });
    }
  }

  Future<void> fetchUsuarios() async {
    final res = await http.get(
      Uri.parse('https://plan-mejora.onrender.com/usuarios'),
      headers: await headers,
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() {
        usuarios = data;
        domiciliarios = data.where((u) => u['rol'] == 'Domiciliario').toList();
      });
    }
  }

  Future<void> eliminarPedido(int id) async {
    final res = await http.delete(
      Uri.parse('https://plan-mejora.onrender.com/pedidos/$id'),
      headers: await headers,
    );
    if (res.statusCode == 200) {
      await fetchPedidos();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Pedido eliminado")));
    }
  }

  Future<void> guardarPedido() async {
    if (pedidoEdicion == null) return;

    final bodyData = {
      'metodo_pago': pedidoEdicion!['metodo_pago'],
      'domiciliario_id': pedidoEdicion!['domiciliario_id'],
      'ubicacion': pedidoEdicion!['ubicacion'],
    };

    final uri = Uri.parse(
      'https://plan-mejora.onrender.com/pedidos/${pedidoEdicion!['id']}',
    );

    final res = await http.put(
      uri,
      headers: await headers,
      body: jsonEncode(bodyData),
    );

    if (res.statusCode == 200) {
      Navigator.pop(context);
      await fetchPedidos();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Pedido actualizado")));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al guardar")));
    }
  }

  String getNombreUsuario(dynamic id) {
    if (id == null) return 'Desconocido';
    final usuario = usuarios.firstWhere((u) => u['id'] == id, orElse: () => {});
    return usuario['nombre'] ?? 'ID $id';
  }

  void abrirFormulario({Map<String, dynamic>? pedido}) {
    setState(() {
      pedidoEdicion =
          pedido != null
              ? Map<String, dynamic>.from(pedido)
              : {
                'usuario_id': 0,
                'ubicacion': "",
                'metodo_pago': 'EFECTIVO',
                'domiciliario_id': null,
                'productos': [],
              };
      isCreating = pedido == null;
    });

    final productosDetalles = pedidoEdicion!['productos'] as List? ?? [];

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: cardColor,
            title: Text(
              isCreating ? "Crear Pedido" : "Editar Pedido",
              style: TextStyle(color: textColor),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isCreating) ...[
                    Text(
                      "Productos:",
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ...productosDetalles.map((prod) {
                      final producto = productos.firstWhere(
                        (p) => p['id'] == prod['producto_id'],
                        orElse: () => {},
                      );
                      final nombre =
                          producto['nombre'] ?? 'ID ${prod['producto_id']}';
                      return Text(
                        "$nombre x${prod['cantidad']}",
                        style: TextStyle(color: textColor),
                      );
                    }),
                    SizedBox(height: 12),
                    Text(
                      "Precio Total: \$${pedidoEdicion!['precio_total'] ?? 0}",
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                  ],
                  // Mostrar el método de pago con opción de edición
                  TextFormField(
                    initialValue: pedidoEdicion!['ubicacion'],
                    decoration: InputDecoration(labelText: "Ubicación"),
                    style: TextStyle(color: textColor),
                    onChanged:
                        (value) =>
                            setState(() => pedidoEdicion!['ubicacion'] = value),
                  ),
                  DropdownButtonFormField<String>(
                    value: pedidoEdicion!['metodo_pago'],
                    decoration: InputDecoration(labelText: "Método de Pago"),
                    dropdownColor: cardColor,
                    items:
                        ['NEQUI', 'DAVIPLATA', 'EFECTIVO'].map((metodo) {
                          return DropdownMenuItem(
                            value: metodo,
                            child: Text(
                              metodo,
                              style: TextStyle(color: textColor),
                            ),
                          );
                        }).toList(),
                    onChanged:
                        (value) => setState(
                          () => pedidoEdicion!['metodo_pago'] = value,
                        ),
                  ),
                  DropdownButtonFormField<int>(
                    value: pedidoEdicion!['domiciliario_id'] as int?,
                    decoration: InputDecoration(labelText: "Domiciliario"),
                    dropdownColor: cardColor,
                    items: [
                      DropdownMenuItem<int>(
                        value: null,
                        child: Text(
                          'Sin asignar',
                          style: TextStyle(color: textColor),
                        ),
                      ),
                    ]..addAll(
                      domiciliarios.map<DropdownMenuItem<int>>(
                        (d) => DropdownMenuItem<int>(
                          value: d['id'],
                          child: Text(
                            d['nombre'],
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ),
                    ),
                    onChanged:
                        (value) => setState(
                          () => pedidoEdicion!['domiciliario_id'] = value,
                        ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cerrar", style: TextStyle(color: appBarColor)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: appBarColor),
                child: Text(isCreating ? 'Crear' : 'Guardar'),
                onPressed: guardarPedido,
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: Row(
          children: [
            Image.asset(
              '../assets/img/LOGO.png', // Asegúrate de tener esta imagen en tu carpeta assets
              width: 35,
              height: 35,
            ),
            SizedBox(width: 10),
            Text("Q'Locura/ Pedidos"),
          ],
        ),
      ),
      body:
          pedidos.isEmpty
              ? Center(
                child: Text(
                  'No hay pedidos',
                  style: TextStyle(color: Colors.white70),
                ),
              )
              : ListView.builder(
                itemCount: pedidos.length,
                itemBuilder: (context, index) {
                  final pedido = pedidos[index];
                  return Card(
                    color: cardColor,
                    margin: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                    child: ListTile(
                      title: Text(
                        'Pedido ID: ${pedido['id']}',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Usuario: ${getNombreUsuario(pedido['usuario_id'])}',
                            style: TextStyle(color: textColor),
                          ),
                          Text(
                            'Método pago: ${pedido['metodo_pago']}',
                            style: TextStyle(color: textColor),
                          ),
                          Text(
                            'Ubicación: ${pedido['ubicacion']}',
                            style: TextStyle(color: textColor),
                          ),
                          Text(
                            'Precio total: \$${pedido['precio_total']}',
                            style: TextStyle(color: textColor),
                          ),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 10,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: editIconColor),
                            onPressed: () => abrirFormulario(pedido: pedido),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: deleteIconColor),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder:
                                    (_) => AlertDialog(
                                      title: Text('Confirmar eliminación'),
                                      content: Text(
                                        '¿Eliminar el pedido ID ${pedido['id']}?',
                                      ),
                                      actions: [
                                        TextButton(
                                          child: Text('Cancelar'),
                                          onPressed:
                                              () => Navigator.pop(context),
                                        ),
                                        TextButton(
                                          child: Text(
                                            'Eliminar',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            eliminarPedido(pedido['id']);
                                          },
                                        ),
                                      ],
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
