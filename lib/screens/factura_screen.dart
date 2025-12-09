import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../provider/carrito_provider.dart';

class FacturaScreen extends StatefulWidget {
  const FacturaScreen({super.key});

  @override
  _FacturaScreenState createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  String metodoPago = '';
  String ubicacion = '';
  String nombreCliente = '';
  bool pedidoEnviado = false;

  final List<String> metodosPagoDisponibles = [
    'EFECTIVO',
    'NEQUI',
    'DAVIPLATA',
  ];

  Future<void> handlePedido() async {
    final carritoProvider = Provider.of<CarritoProvider>(
      context,
      listen: false,
    );
    final carrito = carritoProvider.carrito;

    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    final clienteId = prefs.getInt('usuarioId');

    if (metodoPago.isEmpty || ubicacion.isEmpty || nombreCliente.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos.')),
      );
      return;
    }

    if (!metodosPagoDisponibles.contains(metodoPago)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Método de pago inválido.')));
      return;
    }

    if (token == null || clienteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, inicia sesión.')),
      );
      Navigator.pushReplacementNamed(context, '/');
      return;
    }

    final productos =
        carrito.map((item) {
          return {'producto_id': item.id, 'cantidad': item.cantidad};
        }).toList();

    final body = {
      'ubicacion': ubicacion,
      'metodo_pago': metodoPago,
      'productos': productos,
    };

    try {
      final response = await http.post(
        Uri.parse('https://plan-mejora.onrender.com/pedidos'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        setState(() => pedidoEnviado = true);
        carritoProvider.vaciarCarrito();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Pedido enviado exitosamente!')),
        );
      } else {
        final error = jsonDecode(response.body)['error'] ?? 'Error al enviar';
        throw Exception(error);
      }
    } catch (e) {
      print('Error al enviar pedido: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al realizar pedido.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context).carrito;
    final total = carrito.fold<double>(
      0.0,
      (sum, item) => sum + item.precio * item.cantidad,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/img/LOGO.png', // 🔥 RUTA CORREGIDA
              height: 30,
            ),
            const SizedBox(width: 10),
            const Text("Q'Locura / Confirmar Pedido"),
          ],
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  ...carrito.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Image.network(
                          item.foto,
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                        title: Text(
                          item.nombre,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          'Cantidad: ${item.cantidad}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Text(
                          '\$${(item.precio * item.cantidad).toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),
                  ),
                  const Divider(color: Colors.white70),
                  Text(
                    'Total: \$${total.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.green, fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  buildTextField(
                    'Nombre del cliente',
                    onChanged: (v) => nombreCliente = v,
                  ),
                  buildTextField(
                    'Ubicación / Dirección de entrega',
                    onChanged: (v) => ubicacion = v,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Método de pago',
                    style: TextStyle(color: Colors.white),
                  ),
                  DropdownButtonFormField<String>(
                    dropdownColor: Colors.grey[900],
                    value:
                        metodosPagoDisponibles.contains(metodoPago)
                            ? metodoPago
                            : null,
                    decoration: const InputDecoration(
                      hintText: 'Seleccionar método de pago',
                      hintStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                    items:
                        metodosPagoDisponibles
                            .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)),
                            )
                            .toList(),
                    onChanged:
                        (value) => setState(() => metodoPago = value ?? ''),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: handlePedido,
                icon: const Icon(Icons.check_circle, color: Colors.white),
                label: const Text('Confirmar pedido'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            if (pedidoEnviado)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: Text(
                  '¡Gracias por tu compra!',
                  style: TextStyle(color: Colors.green, fontSize: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(
    String hint, {
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        onChanged: onChanged,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.orange),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
