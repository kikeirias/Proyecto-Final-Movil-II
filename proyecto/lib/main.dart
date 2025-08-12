import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:proyecto/Proyecto_Final/login_y_perfil.dart';
import 'package:proyecto/Proyecto_Final/navigation_controller.dart';

void main() async {
  await GetStorage.init();
  Get.put(NavigationController()); // ← aquí registras tu controlador
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final perfil = GetStorage().read('perfil');
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: perfil != null ?  VistaContenido() : const LoginScreen(),
    );
  }
}
