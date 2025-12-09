import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DomiciliarioReportScreen extends StatefulWidget {
  @override
  _DomiciliarioReportScreenState createState() =>
      _DomiciliarioReportScreenState();
}

class _DomiciliarioReportScreenState extends State<DomiciliarioReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _precioController = TextEditingController();

  TimeOfDay? _horaSalida;
  TimeOfDay? _horaLlegada;

  List<dynamic> _pedidos = [];
  List<dynamic> _productos = [];
  String? _pedidoSeleccionado;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchData() async {
    await Future.wait([_fetchPedidos(), _fetchProductos()]);
  }

  Future<void> _fetchPedidos() async {
    final url = 'https://plan-mejora.onrender.com/pedidos';
    final token = await _getToken();

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          _pedidos = json.decode(response.body);
        });
      } else {
        final body = json.decode(response.body);
        _showError(
          'Error al obtener pedidos: ${body["error"] ?? response.statusCode}',
        );
      }
    } catch (e) {
      _showError('Error de conexión al obtener pedidos: $e');
    }
  }

  Future<void> _fetchProductos() async {
    final url = 'https://plan-mejora.onrender.com/productos';
    final token = await _getToken();

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          _productos = json.decode(response.body);
        });
      } else {
        final body = json.decode(response.body);
        _showError(
          'Error al obtener productos: ${body["error"] ?? response.statusCode}',
        );
      }
    } catch (e) {
      _showError('Error de conexión al obtener productos: $e');
    }
  }

  void _showError(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _seleccionarHora(bool esSalida) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (hora != null) {
      setState(() {
        if (esSalida) {
          _horaSalida = hora;
        } else {
          _horaLlegada = hora;
        }
      });
    }
  }

  String _formatearHora(TimeOfDay hora) {
    return '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _realizarReporte() async {
    if (_formKey.currentState!.validate()) {
      if (_horaSalida == null ||
          _horaLlegada == null ||
          _pedidoSeleccionado == null) {
        _showError('Por favor completa todos los campos');
        return;
      }

      final token = await _getToken();

      final reporte = {
        "hora_salida": _formatearHora(_horaSalida!) + ":00",
        "hora_llegada": _formatearHora(_horaLlegada!) + ":00",
        "precio_total": _precioController.text,
        "pedido_id": _pedidoSeleccionado,
      };

      final url = 'https://plan-mejora.onrender.com/reportes_pedidos';

      try {
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: json.encode(reporte),
        );

        if (response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('¡Reporte enviado exitosamente!')),
          );
          _formKey.currentState!.reset();
          setState(() {
            _horaSalida = null;
            _horaLlegada = null;
            _pedidoSeleccionado = null;
          });
        } else {
          final data = json.decode(response.body);
          _showError(
            'Error: ${data["message"] ?? data["error"] ?? "desconocido"}',
          );
        }
      } catch (e) {
        _showError('Error de conexión al enviar: $e');
      }
    }
  }

  Map<String, dynamic>? get pedidoSeleccionado => _pedidos.firstWhere(
    (p) => p['id'].toString() == _pedidoSeleccionado,
    orElse: () => null,
  );

  Map<String, dynamic>? get productoDelPedido {
    if (pedidoSeleccionado == null) return null;
    return _productos.firstWhere(
      (prod) => prod['id'] == pedidoSeleccionado!['producto_id'],
      orElse: () => null,
    );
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
            const Text("Q'Locura / Panel de Domiciliario"),
          ],
        ),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('token'); // Borra el token de localStorage
              Navigator.of(
                context,
              ).pushReplacementNamed('/'); // Navega a la pantalla de login
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Selecciona un pedido',
                style: TextStyle(color: Colors.white),
              ),
              DropdownButtonFormField<String>(
                dropdownColor: Colors.grey[900],
                value: _pedidoSeleccionado,
                items:
                    _pedidos.map<DropdownMenuItem<String>>((pedido) {
                      return DropdownMenuItem<String>(
                        value: pedido['id'].toString(),
                        child: Text(
                          'Pedido ${pedido['id']} - \$${pedido['total']}',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _pedidoSeleccionado = valor;
                  });
                },
                validator:
                    (value) => value == null ? 'Selecciona un pedido' : null,
              ),
              if (pedidoSeleccionado != null && productoDelPedido != null) ...[
                SizedBox(height: 12),
                Text(
                  'Producto: ${productoDelPedido!['nombre']}',
                  style: TextStyle(color: Colors.orangeAccent),
                ),
                Text(
                  'Ubicación: ${pedidoSeleccionado!['ubicacion'] ?? 'No especificada'}',
                  style: TextStyle(color: Colors.orange),
                ),
                Text(
                  'Precio: \$${productoDelPedido!['precio']}',
                  style: TextStyle(color: Colors.white),
                ),
                if (productoDelPedido!['foto_url'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Image.network(
                      productoDelPedido!['foto_url'],
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
              ],
              SizedBox(height: 16),
              TextFormField(
                controller: _precioController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Precio Total',
                  labelStyle: TextStyle(color: Colors.greenAccent),
                  filled: true,
                  fillColor: Colors.grey[850],
                  border: OutlineInputBorder(),
                ),
                style: TextStyle(color: Colors.white),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Ingresa el precio';
                  if (double.tryParse(value) == null)
                    return 'Debe ser un número';
                  return null;
                },
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _seleccionarHora(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: Text(
                        _horaSalida == null
                            ? 'Seleccionar Hora de Salida'
                            : 'Salida: ${_formatearHora(_horaSalida!)}',
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _seleccionarHora(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: Text(
                        _horaLlegada == null
                            ? 'Seleccionar Hora de Llegada'
                            : 'Llegada: ${_formatearHora(_horaLlegada!)}',
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _realizarReporte,
                icon: Icon(Icons.send),
                label: Text('Enviar Reporte'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
