import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class HistorialActividadesScreen extends StatefulWidget {
  const HistorialActividadesScreen({super.key});

  @override
  State<HistorialActividadesScreen> createState() =>
      _HistorialActividadesScreenState();
}

class _HistorialActividadesScreenState
    extends State<HistorialActividadesScreen> {
  Map<String, dynamic>? resumen;
  List<dynamic> actividades = [];

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'].toString();

    final uri = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/actividades/resumen_y_lista.php?user_id=$userId',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        setState(() {
          resumen = data['resumen'];
          actividades = data['actividades'];
        });
      }
    }
  }

  String formatearFecha(String fechaIso) {
    final fecha = DateTime.parse(fechaIso);
    return "${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')} ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Colors.blue.shade50,  // ← aquí defines el fondo
      appBar: AppBar(title: const Text("Historial de Actividades"),
       backgroundColor: Colors.blue[600], 
      ),
      body: resumen == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  color: Colors.teal.shade50,
                  margin: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.bar_chart, color: Colors.teal),
                            SizedBox(width: 8),
                            Text(
                              "Resumen Total",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "📌 Actividades: ${resumen!['total_actividades'] ?? 0}",
                        ),
                        Text(
                          "📏 Distancia total: ${resumen!['distancia_total'] ?? 0} km",
                        ),
                        Text(
                          "🔥 Calorías totales: ${resumen!['calorias_totales'] ?? 0}",
                        ),
                        Text("👟 Pasos totales: ${resumen!['pasos'] ?? 0}"),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: actividades.length,
                    itemBuilder: (context, index) {
                      final actividad = actividades[index];
                      return Card(
                        
                        
                        color: Colors.grey.shade100,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.directions_walk_outlined,
                            color: Colors.indigo,
                          ),
                          title: Text(
                            "${actividad['tipo_actividad'].toString().toUpperCase()} - ${formatearFecha(actividad['fecha_hora_inicio'])}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                "📏 Distancia: ${actividad['distancia_km']} km",
                              ),
                              Text(
                                "🔥 Calorías: ${actividad['calorias_quemadas']}",
                              ),
                              Text("👟 Pasos: ${actividad['pasos']}"),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
