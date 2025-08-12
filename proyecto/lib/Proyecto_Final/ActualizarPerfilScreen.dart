import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class ActualizarPerfilScreen extends StatefulWidget {
  const ActualizarPerfilScreen({super.key});

  @override
  State<ActualizarPerfilScreen> createState() => _ActualizarPerfilScreenState();
}

class _ActualizarPerfilScreenState extends State<ActualizarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final nombreCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final paisCtrl = TextEditingController();
  final pesoCtrl = TextEditingController();

  File? _imagenSeleccionada;

  @override
  void initState() {
    super.initState();
    final perfil = GetStorage().read('perfil');
    nombreCtrl.text = perfil['nombre'] ?? '';
    emailCtrl.text = perfil['email'] ?? '';
    paisCtrl.text = perfil['pais'] ?? '';
    pesoCtrl.text = perfil['peso_kg'].toString();
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final fuente = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text("Tomar foto"),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.image),
            title: const Text("Seleccionar de galería"),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (fuente == null) return;

    final imagen = await picker.pickImage(source: fuente);
    if (imagen != null) {
      setState(() {
        _imagenSeleccionada = File(imagen.path);
      });
    }
  }

  Future<void> actualizarPerfil() async {
    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'].toString();

    final uri = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/usuarios/actualizar.php',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['user_id'] = userId
      ..fields['nombre'] = nombreCtrl.text
      ..fields['email'] = emailCtrl.text
      ..fields['password'] = passwordCtrl.text
      ..fields['pais'] = paisCtrl.text
      ..fields['peso_kg'] = pesoCtrl.text;

    if (_imagenSeleccionada != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'foto_perfil',
          _imagenSeleccionada!.path,
        ),
      );
    }

    final response = await request.send();
    final responseData = await http.Response.fromStream(response);
    final json = jsonDecode(responseData.body);

    if (json['success']) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('✅ Actualización exitosa'),
          content: const Text(
            'Tu perfil ha sido actualizado correctamente. Deberás volver a iniciar sesión.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                GetStorage().remove('perfil');
                Get.offAllNamed('/');
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error: ${json['error']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = GetStorage().read('perfil');

    // Decide la imagen de perfil actual (o seleccionada)
    Widget avatarWidget;
    if (_imagenSeleccionada != null) {
      avatarWidget = CircleAvatar(
        radius: 55,
        backgroundImage: FileImage(_imagenSeleccionada!),
      );
    } else if (perfil?['foto_perfil'] != null &&
        perfil['foto_perfil'].toString().isNotEmpty) {
      avatarWidget = CircleAvatar(
        radius: 55,
        backgroundImage: MemoryImage(
          base64Decode(perfil['foto_perfil'].toString().split(',').last),
        ),
      );
    } else {
      avatarWidget = CircleAvatar(
        radius: 55,
        backgroundColor: Colors.blue[100],
        child: const Icon(Icons.person, size: 54, color: Colors.white70),
      );
    }

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("Actualizar Perfil"),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 9,
            margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    avatarWidget,
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _seleccionarImagen,
                      icon: const Icon(Icons.image),
                      label: const Text("Seleccionar nueva imagen"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blue[800],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Nueva contraseña (opcional)',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: paisCtrl,
                      decoration: InputDecoration(
                        labelText: 'País',
                        prefixIcon: const Icon(Icons.flag),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: pesoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Peso (kg)',
                        prefixIcon: const Icon(Icons.monitor_weight),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            actualizarPerfil();
                          }
                        },
                        icon: const Icon(Icons.save),
                        label: const Text(
                          "Guardar Cambios",
                          style: TextStyle(fontSize: 17),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
