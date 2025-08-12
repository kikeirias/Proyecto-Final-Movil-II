import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class CancelarAmistadScreen extends StatefulWidget {
  const CancelarAmistadScreen({Key? key}) : super(key: key);

  @override
  _CancelarAmistadScreenState createState() => _CancelarAmistadScreenState();
}

class _CancelarAmistadScreenState extends State<CancelarAmistadScreen> {
  List<dynamic> amigos = [];
  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _obtenerAmigos();
  }

  // Obtener amigos
  Future<void> _obtenerAmigos() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'].toString();

    final url = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/amigos/buscar_amigos_cancelar.php?user_id=$userId',
    );

    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        setState(() {
          amigos = data['amigos'];
        });
      } else {
        setState(() {
          errorMessage = data['error'] ?? 'No se pudieron cargar los amigos';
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

  // Cancelar amistad
  Future<void> _cancelarAmistad(int amigoId) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'];

    final url = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/amigos/cancelar_amistad.php?user_id=$userId&friend_id=$amigoId',
    );

    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        await _obtenerAmigos(); // Refrescar la lista de amigos
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Amistad cancelada correctamente')),
        );
      } else {
        throw Exception(data['error'] ?? 'Error al cancelar amistad');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Lógica para cargar las imágenes desde base64
  ImageProvider? getImageProvider(String? imagen) {
    if (imagen == null || imagen.isEmpty) {
      return null;
    }

    try {
      if (imagen.startsWith('data:image')) {
        final parts = imagen.split(',');
        if (parts.length > 1) {
          return MemoryImage(base64Decode(parts[1]));
        }
        return null;
      } else {
        String cleanBase64 = imagen.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
        while (cleanBase64.length % 4 != 0) {
          cleanBase64 += '=';
        }
        return MemoryImage(base64Decode(cleanBase64));
      }
    } catch (e) {
      return null;
    }
  }

  // Construcción de avatar para cada amigo
  Widget buildFriendAvatar(String? imageData) {
    final provider = getImageProvider(imageData);
    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.blue[100],
      backgroundImage: provider,
      child: provider == null
          ? const Icon(Icons.person, size: 28, color: Colors.white)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Mis Amigos'),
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
              : amigos.isEmpty
                  ? const Center(child: Text('No tienes amigos agregados'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: amigos.length,
                      itemBuilder: (context, index) {
                        final amigo = amigos[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading:
                                buildFriendAvatar(amigo['foto_perfil']),
                            title: Text(amigo['nombre'] ?? 'Sin nombre'),
                            subtitle: Text(amigo['email'] ?? 'Sin email'),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.person_remove,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _cancelarAmistad(amigo['id']),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
