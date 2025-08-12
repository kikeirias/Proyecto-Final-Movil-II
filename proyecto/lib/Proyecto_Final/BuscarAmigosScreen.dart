import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class BuscarAmigosScreen extends StatefulWidget {
  const BuscarAmigosScreen({super.key});

  @override
  State<BuscarAmigosScreen> createState() => _BuscarAmigosScreenState();
}

class _BuscarAmigosScreenState extends State<BuscarAmigosScreen> {
  List<dynamic> amigos = [];
  final TextEditingController _correoCtrl = TextEditingController();
  String? errorMensaje;

  Future<void> buscarAmigos() async {
    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'].toString();

    final url =
        'https://${AppConstants.serverIp}/uth-app/amigos/buscar_amigos.php?user_id=$userId&correo=${_correoCtrl.text}';

    try {
      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      if (data['success']) {
        setState(() {
          amigos = data['amigos'];
          errorMensaje = null;
        });
        debugPrint("[AMIGOS] Datos recibidos: ${jsonEncode(amigos)}");
      } else {
        setState(() {
          amigos = [];
          errorMensaje = data['error'] ?? 'Error desconocido';
        });
      }
    } catch (e) {
      setState(() {
        amigos = [];
        errorMensaje = 'Error de conexión: ${e.toString()}';
      });
    }
  }

  Future<void> agregarAmigo(int amigoId) async {
    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'];

    final url = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/amigos/registrar_amistad.php',
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'amigo_id': amigoId}),
      );

      final data = jsonDecode(response.body);
      if (data['success']) {
        setState(() {
          amigos.removeWhere((a) => a['id'] == amigoId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Amigo agregado correctamente')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Error al agregar amigo')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de conexión: ${e.toString()}')),
      );
    }
  }

  ImageProvider? getImageProvider(String? imagen) {
    if (imagen == null || imagen.isEmpty) {
      debugPrint('[IMAGEN] Imagen vacía o nula');
      return null;
    }

    try {
      if (imagen.startsWith('data:image')) {
        final parts = imagen.split(',');
        if (parts.length > 1) {
          debugPrint(
            '[IMAGEN] Imagen con encabezado base64. Tamaño: ${parts[1].length}',
          );
          return MemoryImage(base64Decode(parts[1]));
        }
        debugPrint(
          '[IMAGEN] Formato base64 con encabezado, pero no separable.',
        );
        return null;
      } else {
        debugPrint(
          '[IMAGEN] Base64 sin encabezado. Tamaño original: ${imagen.length}',
        );
        String cleanBase64 = imagen.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
        while (cleanBase64.length % 4 != 0) {
          cleanBase64 += '=';
        }
        debugPrint(
          '[IMAGEN] Base64 limpio. Tamaño final: ${cleanBase64.length}',
        );
        return MemoryImage(base64Decode(cleanBase64));
      }
    } catch (e) {
      debugPrint('[ERROR] Error al cargar imagen: $e');
      debugPrint(
        '[ERROR] Imagen (primeros 100 chars): ${imagen.substring(0, imagen.length > 100 ? 100 : imagen.length)}',
      );
      return null;
    }
  }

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
      appBar: AppBar(title: const Text('Buscar Amigos'),backgroundColor: Colors.blue[800]),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
        TextField(
  controller: _correoCtrl,
  onSubmitted: (_) => buscarAmigos(),
  decoration: InputDecoration(
    labelText: 'Buscar por correo',
    labelStyle: TextStyle(color: Colors.blue.shade800),
    prefixIcon: Icon(Icons.search, color: Colors.blue.shade800),
    filled: true,
    fillColor: Colors.blue.shade50,
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.blue.shade200),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.blue.shade800, width: 2),
    ),
  ),
),

            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: buscarAmigos,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),backgroundColor: Colors.blue.shade800,foregroundColor: Colors.white,
              ),
              child: const Text('Buscar Amigos'),
            ),
            const SizedBox(height: 16),
            if (errorMensaje != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  errorMensaje!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: amigos.isEmpty
                  ? const Center(
                      child: Text(
                        'No se encontraron amigos',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      itemCount: amigos.length,
                      itemBuilder: (context, index) {
                        final amigo = amigos[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: buildFriendAvatar(amigo['foto_perfil']),
                            title: Text(
                              amigo['nombre'] ?? 'Sin nombre',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(amigo['email'] ?? 'Sin email'),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.person_add_alt_1,
                                color: Colors.blue,
                              ),
                              onPressed: () => agregarAmigo(amigo['id']),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
