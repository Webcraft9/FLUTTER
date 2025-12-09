import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login.dart';
import 'screens/admin_screen.dart';
import 'screens/domiciliario_screen.dart';
import 'screens/menu_usuario_screen.dart';
import 'screens/carrito_screen.dart';
import 'screens/factura_screen.dart'; // Asegúrate de que la pantalla de factura esté importada
import 'provider/carrito_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => CarritoProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App de Reportes',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/admin': (context) => const AdminScreen(),
        '/domiciliario': (context) => DomiciliarioReportScreen(),
        '/cliente': (context) => const MenuUsuarioScreen(),
        '/carrito': (context) => const CarritoScreen(),
        '/factura': (context) => FacturaScreen(),
      },
    );
  }
}
