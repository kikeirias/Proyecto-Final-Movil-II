import 'dart:convert';
import 'package:flutter/material.dart';
//import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:proyecto/Proyecto_Final/api_constants.dart';
import 'package:get_storage/get_storage.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  List<dynamic> rankingAmigos = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    obtenerRanking();
  }

  Future<void> obtenerRanking() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'];

    final url = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/amigos/ranking.php?user_id=$userId',
    );

    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        setState(() {
          rankingAmigos = data['data'];
        });
      } else {
        setState(() {
          errorMessage = data['error'] ?? 'Error desconocido';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error de conexión: ${e.toString()}';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  ImageProvider? getImageProvider(String? imagen) {
    if (imagen == null || imagen.isEmpty) {
      return const AssetImage('assets/images/default_avatar.png');

    }

    try {
      if (imagen.startsWith('data:image')) {
        final parts = imagen.split(',');
        return MemoryImage(base64Decode(parts[1]));
      }
      return NetworkImage(imagen);
    } catch (e) {
      return const AssetImage('assets/images/default_avatar.png');
    }
  }

  Widget buildFriendRankingItem(Map<String, dynamic> amigo) {
    final totalDistancia = amigo['total_distancia_km'] ?? 0.0;
    final totalActividades = amigo['total_actividades'] ?? 0;
    final totalPasos = amigo['total_pasos'] ?? 0;
    final totalCalorias = amigo['total_calorias_quemadas'] ?? 0.0;
    final nombre = amigo['nombre'] ?? 'Sin nombre';
    final pais = amigo['pais'] ?? 'Sin país';
    final fotoPerfil = amigo['foto_perfil'];
    final ranking = amigo['ranking'] ?? 'N/A';
    final esUsuarioActual = amigo['es_usuario_actual'] ?? false;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: esUsuarioActual
            ? BoxDecoration(
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Fila superior: Imagen + Nombre + Ranking
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: getImageProvider(fotoPerfil),
                    radius: 24,
                    backgroundColor: Colors.blue[50],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              nombre,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: esUsuarioActual
                                    ? Colors.blue
                                    : Colors.black,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (esUsuarioActual)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.person,
                                  size: 16,
                                  color: Colors.blue,
                                ),
                              ),
                          ],
                        ),
                        Text(
                          pais,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '#$ranking',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Primera fila de estadísticas: Distancia y Actividades
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem(
                    icon: Icons.directions_walk,
                    value: '${totalDistancia.toStringAsFixed(1)} km',
                    label: 'Distancia',
                    active: totalDistancia > 0,
                  ),
                  _buildStatItem(
                    icon: Icons.fitness_center,
                    value: '$totalActividades',
                    label: 'Actividades',
                    active: totalActividades > 0,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Segunda fila de estadísticas: Pasos y Calorías
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem(
                    icon: Icons.directions_run,
                    value: '$totalPasos',
                    label: 'Pasos',
                    active: totalPasos > 0,
                  ),
                  _buildStatItem(
                    icon: Icons.local_fire_department,
                    value: '${totalCalorias.toStringAsFixed(0)} cal',
                    label: 'Calorías',
                    active: totalCalorias > 0,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required bool active,
  }) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? Colors.blue : Colors.grey, size: 18),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: active ? Colors.black : Colors.grey,
                ),
              ),
            ],
          ),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Ranking de Amigos'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue[600],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            )
          : rankingAmigos.isEmpty
          ? const Center(child: Text('No hay amigos en el ranking'))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 16),
              itemCount: rankingAmigos.length,
              itemBuilder: (context, index) {
                final amigo = rankingAmigos[index];
                return buildFriendRankingItem(amigo);
              },
            ),
    );
  }
}
