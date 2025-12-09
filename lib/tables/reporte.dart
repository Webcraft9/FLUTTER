import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReporteScreen extends StatefulWidget {
  @override
  _ReporteScreenState createState() => _ReporteScreenState();
}

class _ReporteScreenState extends State<ReporteScreen> {
  List reportes = [];
  List pedidos = [];
  bool isLoading = true;
  Map<String, dynamic> reporteEdicion = {};
  bool isCreating = false;
  bool isEditing = false;

  final apiUrl = 'https://plan-mejora.onrender.com/reportes_pedidos';
  final pedidosUrl = 'https://plan-mejora.onrender.com/pedidos';

  final TextEditingController horaSalidaController = TextEditingController();
  final TextEditingController horaLlegadaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    setState(() => isLoading = true);
    await fetchPedidos();
    await fetchReportes();
    setState(() => isLoading = false);
  }

  Future<void> fetchReportes() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          reportes = json.decode(res.body);
        });
        print("Reportes cargados: $reportes");
      }
    } catch (e) {
      print('Error al obtener reportes: $e');
    }
  }

  Future<void> fetchPedidos() async {
    try {
      final res = await http.get(Uri.parse(pedidosUrl));
      if (res.statusCode == 200) {
        setState(() {
          pedidos = json.decode(res.body);
        });
      }
    } catch (e) {
      print('Error al obtener pedidos: $e');
    }
  }

  void openModal({Map? reporte, bool crear = false}) {
    final now = TimeOfDay.now();
    final nowFormatted =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00';

    setState(() {
      reporteEdicion =
          reporte != null
              ? {
                ...Map<String, dynamic>.from(reporte),
                'hora_salida': reporte['hora_salida'] ?? nowFormatted,
                'hora_llegada': reporte['hora_llegada'] ?? nowFormatted,
              }
              : {
                'hora_salida': nowFormatted,
                'hora_llegada': nowFormatted,
                'precio_total': 0,
                'pedido_id': null,
              };

      horaSalidaController.text = reporteEdicion['hora_salida'];
      horaLlegadaController.text = reporteEdicion['hora_llegada'];

      isCreating = crear;
      isEditing = !crear;
    });

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: Text(
              isCreating ? 'Agregar Reporte' : 'Editar Reporte',
              style: TextStyle(color: Colors.orange),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  _timePickerField(
                    'Hora Salida',
                    'hora_salida',
                    horaSalidaController,
                  ),
                  _timePickerField(
                    'Hora Llegada',
                    'hora_llegada',
                    horaLlegadaController,
                  ),
                  _textField('Precio Total', 'precio_total', isNumber: true),
                  DropdownButtonFormField<int>(
                    dropdownColor: Colors.grey[800],
                    value:
                        pedidos.any(
                              (p) => p['id'] == reporteEdicion['pedido_id'],
                            )
                            ? reporteEdicion['pedido_id']
                            : null,
                    decoration: InputDecoration(
                      labelText: 'Pedido',
                      labelStyle: TextStyle(color: Colors.white),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.greenAccent),
                      ),
                    ),
                    items:
                        pedidos.map<DropdownMenuItem<int>>((pedido) {
                          return DropdownMenuItem<int>(
                            value: pedido['id'],
                            child: Text(
                              'Pedido #${pedido['id']} - ${pedido['ubicacion'] ?? 'Sin ubicación'}',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }).toList(),
                    onChanged:
                        (val) =>
                            setState(() => reporteEdicion['pedido_id'] = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancelar", style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: saveReporte,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text("Guardar"),
              ),
            ],
          ),
    ).then((_) {
      setState(() {
        isCreating = false;
        isEditing = false;
      });
    });
  }

  Widget _textField(String label, String key, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.greenAccent),
          ),
        ),
        controller: TextEditingController(text: '${reporteEdicion[key] ?? ''}'),
        onChanged:
            (val) =>
                reporteEdicion[key] = isNumber ? int.tryParse(val) ?? 0 : val,
      ),
    );
  }

  Widget _timePickerField(
    String label,
    String key,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: () async {
          final initialTime = _parseTime(reporteEdicion[key] ?? '00:00:00');
          final picked = await showTimePicker(
            context: context,
            initialTime: initialTime,
          );
          if (picked != null) {
            final formatted =
                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00';
            setState(() {
              reporteEdicion[key] = formatted;
              controller.text = formatted;
            });
          }
        },
        child: AbsorbPointer(
          child: TextField(
            controller: controller,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Colors.white),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.greenAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TimeOfDay _parseTime(String timeString) {
    final parts = timeString.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> saveReporte() async {
    final isNew = isCreating;
    final url = isNew ? apiUrl : '$apiUrl/${reporteEdicion['id']}';
    final method = isNew ? 'POST' : 'PUT';

    final response =
        await (method == 'POST'
            ? http.post(
              Uri.parse(url),
              body: json.encode(reporteEdicion),
              headers: {'Content-Type': 'application/json'},
            )
            : http.put(
              Uri.parse(url),
              body: json.encode(reporteEdicion),
              headers: {'Content-Type': 'application/json'},
            ));

    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.pop(context);
      fetchReportes();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Reporte guardado con éxito')));
    } else {
      print('Error al guardar');
    }
  }

  Future<void> deleteReporte(int id) async {
    final confirm = await showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: Text(
              "¿Eliminar reporte?",
              style: TextStyle(color: Colors.orange),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text("Cancelar", style: TextStyle(color: Colors.red)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text("Eliminar", style: TextStyle(color: Colors.green)),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 200) {
        fetchReportes();
      }
    }
  }

  String getPedidoDescripcion(dynamic pedidoId) {
    final pedido = pedidos.firstWhere(
      (p) => p['id'].toString() == pedidoId.toString(),
      orElse: () => {},
    );
    if (pedido.isEmpty) return '❗ Sin pedido asignado';
    return 'Pedido #${pedido['id']} - ${pedido['ubicacion'] ?? 'Sin ubicación'}';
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
            const Text("Q'Locura / Reportes de Pedidos"),
          ],
        ),
        backgroundColor: Colors.orange,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openModal(crear: true),
        backgroundColor: Colors.orange,
        child: Icon(Icons.add),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.orange))
              : reportes.isEmpty
              ? Center(
                child: Text(
                  'No hay reportes disponibles',
                  style: TextStyle(color: Colors.white),
                ),
              )
              : ListView(
                children:
                    reportes.map((r) {
                      return Card(
                        color: Colors.grey[850],
                        margin: EdgeInsets.all(8),
                        child: ListTile(
                          title: Text(
                            'ID: ${r['id']} - Precio: ${r['precio_total']}',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            'Salida: ${r['hora_salida']} - Llegada: ${r['hora_llegada']}\n${getPedidoDescripcion(r['pedido'])}',
                            style: TextStyle(color: Colors.grey),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.green),
                                onPressed: () => openModal(reporte: r),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteReporte(r['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
              ),
    );
  }
}
