import 'pedido_detalle.dart';

class Pedido {
  final int usuarioId;
  final String ubicacion;
  final String metodoPago;
  final double precioTotal;
  final List<PedidoDetalle> productos;

  Pedido({
    required this.usuarioId,
    required this.ubicacion,
    required this.metodoPago,
    required this.precioTotal,
    required this.productos,
  });

  Map<String, dynamic> toJson() {
    return {
      'usuario_id': usuarioId,
      'ubicacion': ubicacion,
      'metodo_pago': metodoPago,
      'precio_total': precioTotal,
      'productos': productos.map((e) => e.toJson()).toList(),
    };
  }
}
