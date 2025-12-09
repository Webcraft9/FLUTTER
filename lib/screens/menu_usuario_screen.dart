import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../provider/carrito_provider.dart';
import '../screens/carrito_screen.dart';

class MenuUsuarioScreen extends StatefulWidget {
  const MenuUsuarioScreen({super.key});

  @override
  _MenuUsuarioScreenState createState() => _MenuUsuarioScreenState();
}

class _MenuUsuarioScreenState extends State<MenuUsuarioScreen> {
  List productos = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchProductos();
  }

  Future<void> fetchProductos() async {
    try {
      final res = await http.get(
        Uri.parse('https://plan-mejora.onrender.com/productos'),
      );
      if (res.statusCode == 200) {
        setState(() {
          productos = json.decode(res.body);
          isLoading = false;
        });
      } else {
        throw Exception('Error al obtener productos');
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> cerrarSesion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('¿Cerrar sesión?'),
            content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
            actions: [
              TextButton(
                child: const Text('Cancelar'),
                onPressed: () => Navigator.pop(context, false),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('Cerrar sesión'),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sesión cerrada')));

      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carritoProvider = Provider.of<CarritoProvider>(context);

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
            const Text("Q'Locura / Menú"),
          ],
        ),
        titleTextStyle: const TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CarritoScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            tooltip: 'Cerrar sesión',
            onPressed: cerrarSesion,
          ),
        ],
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : hasError
              ? const Center(
                child: Text(
                  'Error al cargar productos',
                  style: TextStyle(color: Colors.white),
                ),
              )
              : productos.isEmpty
              ? const Center(
                child: Text(
                  'No hay productos disponibles',
                  style: TextStyle(color: Colors.white),
                ),
              )
              : Padding(
                padding: const EdgeInsets.all(16),
                child: ListView.builder(
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    final p = productos[index];
                    return TarjetaProducto(
                      id: p['id'],
                      nombre: p['nombre'],
                      descripcion: p['descripcion'] ?? '',
                      foto: p['foto_url'] ?? '',
                      precio: (p['precio'] as num).toDouble(),
                      categoria: p['categoria'] ?? '',
                      onAgregar: () {
                        carritoProvider.agregarAlCarrito(
                          ItemCarrito(
                            id: p['id'],
                            nombre: p['nombre'],
                            foto: p['foto_url'] ?? '',
                            precio: (p['precio'] as num).toDouble(),
                            cantidad: 1,
                          ),
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Producto añadido al carrito ✅'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
    );
  }
}

class TarjetaProducto extends StatefulWidget {
  final int id;
  final String nombre;
  final String descripcion;
  final String foto;
  final double precio;
  final String categoria;
  final VoidCallback onAgregar;

  const TarjetaProducto({
    super.key,
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.foto,
    required this.precio,
    required this.categoria,
    required this.onAgregar,
  });

  @override
  State<TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<TarjetaProducto> {
  int cantidad = 1;

  @override
  Widget build(BuildContext context) {
    final carritoProvider = Provider.of<CarritoProvider>(
      context,
      listen: false,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      color: const Color(0xFF1E1E1E),
      child: Column(
        children: [
          if (widget.foto.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.network(
                widget.foto,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => const SizedBox(
                      height: 180,
                      child: Center(
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.categoria,
                  style: TextStyle(color: Colors.grey[400]),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.descripcion,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  'Precio: \$${widget.precio.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.orange, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (cantidad > 1) {
                              setState(() => cantidad--);
                            }
                          },
                          icon: const Icon(Icons.remove, color: Colors.white),
                        ),
                        Text(
                          cantidad.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() => cantidad++);
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        carritoProvider.agregarAlCarrito(
                          ItemCarrito(
                            id: widget.id,
                            nombre: widget.nombre,
                            foto: widget.foto,
                            precio: widget.precio * cantidad,
                            cantidad: cantidad,
                          ),
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Añadido $cantidad x ${widget.nombre} al carrito ✅',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text('Comprar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
