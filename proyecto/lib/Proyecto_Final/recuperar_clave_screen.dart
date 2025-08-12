import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class RecuperarClaveScreen extends StatefulWidget {
  const RecuperarClaveScreen({super.key});

  @override
  State<RecuperarClaveScreen> createState() => _RecuperarClaveScreenState();
}

class _RecuperarClaveScreenState extends State<RecuperarClaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();

  Future<void> _confirmarRecuperacion() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Confirmar acción"),
          content: const Text(
            "¿Estás seguro de que deseas recuperar tu contraseña?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                recuperarClave();
              },
              child: const Text("Aceptar"),
            ),
          ],
        ),
      );
    }
  }

  Future<void> recuperarClave() async {
    final uri = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/usuarios/recuperar_clave.php?email=${emailCtrl.text}',
    );

    final response = await http.get(uri);
    final data = jsonDecode(response.body);

    if (data['success']) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text("✅ Contraseña enviada"),
          content: Text(data['message']),
          actions: [
            TextButton(
              onPressed: () {
                GetStorage().erase(); // Cierra sesión
                Navigator.of(ctx).pop();
                Navigator.pushReplacementNamed(context, '/');
              },
              child: const Text("Aceptar"),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error: ${data['message']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("Recuperar Contraseña"),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 9,
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ícono principal
                    CircleAvatar(
                      backgroundColor: Colors.blue[100],
                      radius: 44,
                      child: const Icon(
                        Icons.mail_lock,
                        size: 48,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ingrese su correo y le enviaremos una nueva contraseña.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _confirmarRecuperacion,
                        icon: const Icon(Icons.send),
                        label: const Text(
                          'Recuperar contraseña',
                          style: TextStyle(fontSize: 16),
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
