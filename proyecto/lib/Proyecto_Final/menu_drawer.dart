import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

// Importa tus pantallas aquí
import 'package:proyecto/Proyecto_Final/ActualizarPerfilScreen.dart';
import 'package:proyecto/Proyecto_Final/BuscarAmigosScreen.dart';
//import 'package:proyecto/Proyecto_Final/CambiarContrasenaScreen.dart';
import 'package:proyecto/Proyecto_Final/CancelarAmistadScreen.dart';
import 'package:proyecto/Proyecto_Final/Crear_Usuario.dart';
import 'package:proyecto/Proyecto_Final/HistorialActividadesScreen.dart';
import 'package:proyecto/Proyecto_Final/RankingAmigosScreen%20.dart';
import 'package:proyecto/Proyecto_Final/estadisticas_mensuales.dart';
import 'package:proyecto/Proyecto_Final/login_y_perfil.dart';
import 'package:proyecto/Proyecto_Final/navigation_controller.dart';
import 'package:proyecto/Proyecto_Final/recuperar_clave_screen.dart';

class MenuDrawer extends StatelessWidget {
  MenuDrawer({super.key});
  final NavigationController navController = Get.find<NavigationController>();
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    final perfil = box.read('perfil') ?? {};
    final String nombre = perfil['nombre'] ?? 'Invitado';
    final String correo = perfil['email'] ?? 'correo@email.com';
    final String? fotoPerfil = perfil['foto_perfil'];

    Widget drawerAvatar;
    if (fotoPerfil != null && fotoPerfil.isNotEmpty) {
      if (fotoPerfil.startsWith('data:image')) {
        drawerAvatar = CircleAvatar(
          radius: 28,
          backgroundImage: MemoryImage(
            base64Decode(fotoPerfil.split(',').last),
          ),
        );
      } else {
        drawerAvatar = CircleAvatar(
          radius: 28,
          backgroundImage: NetworkImage(fotoPerfil),
        );
      }
    } else {
      drawerAvatar = CircleAvatar(
        radius: 28,
        backgroundColor: Colors.blue[100],
        child: const Icon(Icons.person, size: 34, color: Colors.white70),
      );
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue[800],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                drawerAvatar,
                const SizedBox(height: 10),
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(
                  correo,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // --- Categoría Usuario ---
          const ListTile(
            title: Text(
              'USUARIO',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.edit, color: Colors.blue[800]),
            title: const Text('Actualizar Perfil'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => ActualizarPerfilScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.person_add, color: Colors.blue[800]),
            title: const Text('Agregar Usuario'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => RegistroUsuarioScreen());
            },
          ),
       //   ListTile(
        //    leading: Icon(Icons.password, color: Colors.blue[800]),
        //    title: const Text('Cambiar Contraseña'),
        //    onTap: () {
         //     Navigator.pop(context);
          //    Get.to(() => CambiarContrasenaScreen());
          //  },
         // ),
          ListTile(
            leading: Icon(Icons.security, color: Colors.blue[800]),
            title: const Text('Recuperar Contraseña'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => RecuperarClaveScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.directions_walk_outlined, color: Colors.blue[800]),
            title: const Text('Historial Personal'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const HistorialActividadesScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.blue[800]),
            title: const Text('Estadística Mensual'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => EstadisticasMensualesScreen());
            },
          ),

          const Divider(),

          // --- Categoría Amigos ---
          const ListTile(
            title: Text(
              'AMIGOS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.search_rounded, color: Colors.blue[800]),
            title: const Text('Buscar Amigos'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => BuscarAmigosScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.blue[800]),
            title: const Text('Eliminar Amigos'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => CancelarAmistadScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.emoji_events, color: Colors.blue[800]),
            title: const Text('Ranking'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => RankingScreen());
            },
          ),

          const Divider(),

          // --- Cerrar sesión ---
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              final storage = GetStorage();
              storage.erase();
              Get.offAll(() => const LoginScreen());
            },
          ),
        ],
      ),
    );
  }
}
