import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:proyecto/Proyecto_Final/Crear_Usuario.dart';
import 'package:proyecto/Proyecto_Final/MapaActividadScreen.dart';
import 'package:proyecto/Proyecto_Final/api_constants.dart';
import 'package:proyecto/Proyecto_Final/recuperar_clave_screen.dart';
import 'menu_drawer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final perfil = box.read('perfil');
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Perfil App',
      home: perfil != null ? const VistaContenido() : const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> login() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final uri = Uri.parse('https://${AppConstants.serverIp}/uth-app/usuarios/login.php');
      final response = await http.post(
        uri,
        body: {'email': emailCtrl.text, 'password': passwordCtrl.text},
      );

      final data = jsonDecode(response.body);
      if (data['success']) {
        final box = GetStorage();
        box.write('perfil', data['perfil']);
        Get.offAll(() => const VistaContenido());
      } else {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Usuario no encontrado"),
            content: Text(data['error'] ?? "Verifica tus datos e intenta de nuevo."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cerrar"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Ocurrió un error al conectar con el servidor. Intenta de nuevo más tarde."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cerrar"),
            ),
          ],
        ),
      );
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 10,
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 38),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blue[100],
                      child: const Icon(
                        Icons.person,
                        size: 62,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        prefixIcon: const Icon(Icons.email),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        final emailRegExp = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                        if (!emailRegExp.hasMatch(value)) {
                          return 'Ingrese un correo válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        if (value.length < 8) {
                          return 'Mínimo 8 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  login();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Iniciar Sesión',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const RecuperarClaveScreen());
                      },
                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const RegistroUsuarioScreen());
                      },
                      child: const Text(
                        '¿No tienes cuenta? Regístrate aquí',
                        style: TextStyle(color: Colors.green),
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
class VistaContenido extends StatelessWidget {
  const VistaContenido({super.key});

  @override
  Widget build(BuildContext context) {
    final perfil = GetStorage().read('perfil');

    // Si no hay perfil, regresa al login (o muestra un widget informativo)
    if (perfil == null) {
      // Puede redirigir o mostrar mensaje
      Future.microtask(() => Get.offAll(() => const LoginScreen()));
      return const Center(child: CircularProgressIndicator());
    }

    // Imagen de perfil segura
    ImageProvider fotoPerfil;
    if (perfil['foto_perfil'] != null &&
        perfil['foto_perfil'].toString().isNotEmpty) {
      final foto = perfil['foto_perfil'].toString();
      if (foto.startsWith('http')) {
        fotoPerfil = NetworkImage(foto);
      } else if (foto.contains(',')) {
        fotoPerfil = MemoryImage(base64Decode(foto.split(',').last));
      } else {
        fotoPerfil = MemoryImage(base64Decode(foto));
      }
    } else {
      fotoPerfil = const AssetImage('assets/images/default_avatar.png');
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Mi Perfil")),
      drawer: MenuDrawer(),
      backgroundColor: Colors.blue[50],
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: Colors.blue[100],
                    backgroundImage: fotoPerfil,
                  ),
                  const SizedBox(height: 18),
                  // Evita errores con ?? ''
                  Text(
                    perfil['nombre'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const Divider(height: 26, thickness: 1.3),
                  ListTile(
                    leading: const Icon(Icons.email, color: Colors.indigo),
                    title: Text(perfil['email'] ?? ''),
                  ),
                  ListTile(
                    leading: const Icon(Icons.flag, color: Colors.deepOrange),
                    title: Text(perfil['pais'] ?? ''),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.monitor_weight,
                      color: Colors.green,
                    ),
                    title: Text('${perfil['peso_kg'] ?? ''} kg'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.date_range, color: Colors.purple),
                    title: Text(perfil['fecha_registro'] ?? ''),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.directions_walk),
                      label: const Text("Iniciar Actividad"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: () {
                        Get.to(() => const MapaActividadScreen());
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

