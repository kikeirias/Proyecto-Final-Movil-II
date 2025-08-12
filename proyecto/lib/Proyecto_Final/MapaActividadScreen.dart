import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:pedometer/pedometer.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:proyecto/Proyecto_Final/api_constants.dart';

class MapaActividadScreen extends StatefulWidget {
  const MapaActividadScreen({super.key});

  @override
  State<MapaActividadScreen> createState() => _MapaActividadScreenState();
}

class _MapaActividadScreenState extends State<MapaActividadScreen> {
  GoogleMapController? _mapController;
  Location _location = Location();
  StreamSubscription<LocationData>? _locationSub;
  StreamSubscription<StepCount>? _stepSub;

  List<LatLng> _ruta = [];
  int _pasos = 0;
  double _distancia = 0.0;
  DateTime? _inicio;
  DateTime? _fin;
  String _tipoActividad = "caminata";

  final tipos = ['caminata', 'trote', 'bicicleta'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _iniciarActividad());
  }

  Future<void> _iniciarActividad() async {
    _inicio = DateTime.now();

    if (!await Permission.activityRecognition.request().isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permiso de actividad física denegado.")),
      );
      return;
    }

    if (!await Permission.location.request().isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permiso de ubicación denegado.")),
      );
      return;
    }

    if (!await _location.serviceEnabled()) {
      if (!await _location.requestService()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Servicio de ubicación no habilitado.")),
        );
        return;
      }
    }

    _location.changeSettings(interval: 5000, distanceFilter: 5);

    _locationSub = _location.onLocationChanged.listen((data) {
      if (data.latitude == null || data.longitude == null) return;
      final posicion = LatLng(data.latitude!, data.longitude!);
      setState(() {
        if (_ruta.isNotEmpty) {
          _distancia += _calcularDistancia(_ruta.last, posicion);
        }
        _ruta.add(posicion);
      });
      _mapController?.animateCamera(CameraUpdate.newLatLng(posicion));
    });

    _stepSub = Pedometer.stepCountStream.listen(
      (StepCount event) {
        setState(() {
          _pasos += 1;
        });
      },
      onError: (error) {
        debugPrint("Error en pedómetro: $error");
      },
      cancelOnError: true,
    );
  }

  double _calcularDistancia(LatLng start, LatLng end) {
    const R = 6371000;
    final dLat = (end.latitude - start.latitude) * (pi / 180);
    final dLng = (end.longitude - start.longitude) * (pi / 180);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(start.latitude * pi / 180) *
            cos(end.latitude * pi / 180) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c / 1000;
  }

  void _detenerActividad() {
    _fin = DateTime.now();
    _locationSub?.cancel();
    _stepSub?.cancel();
    _guardarActividad();
  }

  Future<void> _guardarActividad() async {
    if (_ruta.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No se detectó ninguna ruta para guardar."),
        ),
      );
      return;
    }

    final perfil = GetStorage().read('perfil');
    final userId = perfil['user_id'].toString();
    final peso = double.tryParse(perfil['peso_kg'].toString()) ?? 60;

    final duracionHoras = _fin!.difference(_inicio!).inMinutes / 60;
    double calorias = 0;

    switch (_tipoActividad) {
      case 'caminata':
        calorias = peso * 3.5 * duracionHoras;
        break;
      case 'trote':
        calorias = peso * 7.0 * duracionHoras;
        break;
      case 'bicicleta':
        calorias = peso * 6.0 * duracionHoras;
        break;
    }

    final uri = Uri.parse(
      'https://${AppConstants.serverIp}/uth-app/actividades/registraractividades.php',
    );

    final datos = {
      "user_id": userId,
      "fecha_hora_inicio": _inicio!
          .toIso8601String()
          .replaceFirst('T', ' ')
          .split('.')[0],
      "fecha_hora_fin": _fin!
          .toIso8601String()
          .replaceFirst('T', ' ')
          .split('.')[0],
      "distancia_km": _distancia.toStringAsFixed(3),
      "calorias_quemadas": calorias.toStringAsFixed(1),
      "pasos": _pasos,
      "tipo_actividad": _tipoActividad,
      "ruta_gps": _ruta
          .map((e) => {"lat": e.latitude, "lng": e.longitude})
          .toList(),
      "ruta_inicio": "${_ruta.first.latitude},${_ruta.first.longitude}",
      "ruta_fin": "${_ruta.last.latitude},${_ruta.last.longitude}",
    };

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(datos),
    );

    final data = jsonDecode(response.body);
    if (data['success']) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("✅ Actividad Guardada"),
          content: const Text("Tu actividad fue registrada con éxito."),
          actions: [
            TextButton(
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Text("Aceptar"),
            ),
          ],
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error: ${data['error']}")));
    }
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _stepSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ruta en tiempo real")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: DropdownButtonFormField<String>(
              value: _tipoActividad,
              onChanged: (value) => setState(() => _tipoActividad = value!),
              items: tipos
                  .map(
                    (tipo) => DropdownMenuItem(
                      value: tipo,
                      child: Text(tipo.toUpperCase()),
                    ),
                  )
                  .toList(),
              decoration: const InputDecoration(
                labelText: "Tipo de Actividad",
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Pasos: $_pasos"),
                Text("KM: ${_distancia.toStringAsFixed(3)}"),
              ],
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(14.0818, -87.2068),
                zoom: 15,
              ),
              onMapCreated: (controller) => _mapController = controller,
              myLocationEnabled: true,
              polylines: {
                Polyline(
                  polylineId: const PolylineId("ruta"),
                  points: _ruta,
                  color: Colors.blue,
                  width: 5,
                ),
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.stop),
              onPressed: _detenerActividad,
              label: const Text("Finalizar Actividad"),
            ),
          ),
        ],
      ),
    );
  }
}
