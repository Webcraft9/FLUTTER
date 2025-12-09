import 'package:flutter/material.dart';

class AppBarQLocura extends StatelessWidget implements PreferredSizeWidget {
  final String titulo;
  final Color backgroundColor;

  const AppBarQLocura({
    Key? key,
    required this.titulo,
    this.backgroundColor = Colors.deepOrangeAccent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 4,
      title: Row(
        children: [
          Image.asset(
            'assets/img/LOGO.png', // Asegúrate de que el logo esté en esta ruta
            height: 35,
          ),
          const SizedBox(width: 10),
          Text(
            "Q'Locura | $titulo",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}