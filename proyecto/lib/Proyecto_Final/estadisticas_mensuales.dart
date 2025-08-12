import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class EstadisticasMensualesScreen extends StatefulWidget {
  const EstadisticasMensualesScreen({super.key});

  @override
  State<EstadisticasMensualesScreen> createState() =>
      _EstadisticasMensualesScreenState();
}

class _EstadisticasMensualesScreenState
    extends State<EstadisticasMensualesScreen> {
  List<dynamic> estadisticas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarEstadisticas();
  }

  Future<void> cargarEstadisticas() async {
    final perfil = GetStorage().read('perfil');
    if (perfil == null || !perfil.containsKey('user_id')) {
      setState(() {
        cargando = false;
      });
      return;
    }
    final userId = perfil['user_id'].toString();
    final uri = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/actividades/estadisticas_mes.php?user_id=$userId',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        setState(() {
          estadisticas = data['data'];
          cargando = false;
        });
      } else {
        setState(() {
          cargando = false;
        });
      }
    } else {
      setState(() {
        cargando = false;
      });
    }
  }

  String nombreMes(int numeroMes) {
    const meses = [
      '',
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];
    return meses[numeroMes];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Colors.blue.shade50,
      appBar: AppBar(title: const Text("Estadísticas Mensuales"),
       backgroundColor: Colors.blue[600], 
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : estadisticas.isEmpty
              ? Center(
                  child: Text(
                    "No hay estadísticas mensuales aún.\nRegistra tu primera actividad.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: estadisticas.length,
                  itemBuilder: (context, index) {
                    final mes = estadisticas[index];
                    return Card(
                      
                       color: Colors.grey.shade100,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today,
                            color: Colors.indigo),
                        title: Text(
                          nombreMes(mes['mes']),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Actividades: ${mes['total_actividades']}"),
                            Text("Distancia: ${mes['distancia_total']} km"),
                            Text("Calorías: ${mes['calorias_totales']}"),
                            Text("Pasos: ${mes['pasos']}"),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
