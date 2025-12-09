import 'package:flutter/material.dart';

class ItemCarrito {
  final int id;
  final String nombre;
  final String foto;
  final double precio;
  int cantidad;

  ItemCarrito({
    required this.id,
    required this.nombre,
    required this.foto,
    required this.precio,
    this.cantidad = 1,
  });
}

class CarritoProvider extends ChangeNotifier {
  final List<ItemCarrito> _carrito = [];
  String? _token;

  List<ItemCarrito> get carrito => _carrito;
  String? get token => _token;

  double get precioTotal {
    return _carrito.fold(0.0, (sum, item) => sum + item.precio * item.cantidad);
  }

  void iniciarSesion(String token) {
    _token = token;
    notifyListeners();
  }

  void agregarAlCarrito(ItemCarrito nuevo) {
    final index = _carrito.indexWhere((item) => item.id == nuevo.id);
    if (index != -1) {
      _carrito[index].cantidad += nuevo.cantidad;
    } else {
      _carrito.add(nuevo);
    }
    notifyListeners();
  }

  void eliminarDelCarrito(ItemCarrito item) {
    _carrito.removeWhere((e) => e.id == item.id);
    notifyListeners();
  }

  void vaciarCarrito() {
    _carrito.clear();
    notifyListeners();
  }
}
