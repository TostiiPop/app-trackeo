import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  StreamController<Position>? _locationController;
  Stream<Position>? _locationStream;
  StreamSubscription<Position>? _positionSubscription;
  
  Stream<Position> get locationStream => _locationStream!;
  
  Future<void> initialize() async {
    try {
      // Solicitar permisos
      await _requestPermissions();
      
      // Configurar stream de ubicación
      _locationController = StreamController<Position>.broadcast();
      _locationStream = _locationController!.stream;
      
      print('LocationService inicializado correctamente');
    } catch (e) {
      print('Error al inicializar LocationService: $e');
      rethrow;
    }
  }
  
  Future<void> _requestPermissions() async {
    try {
      // Verificar si los servicios de ubicación están habilitados
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Los servicios de ubicación están deshabilitados. Por favor actívalos en configuración.');
      }
      
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Permisos de ubicación denegados');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Permisos de ubicación denegados permanentemente. Ve a configuración para habilitarlos.');
      }
      
      print('Permisos de ubicación concedidos: $permission');
    } catch (e) {
      print('Error al solicitar permisos: $e');
      rethrow;
    }
  }
  
  Future<void> startLocationTracking() async {
    try {
      // Obtener ubicación actual primero
      Position currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      print('Ubicación inicial obtenida: ${currentPosition.latitude}, ${currentPosition.longitude}');
      _locationController?.add(currentPosition);
      
      // Configurar stream de ubicación
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // Actualizar cada 5 metros
      );
      
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen(
        (Position position) {
          print('Nueva ubicación: ${position.latitude}, ${position.longitude}');
          _locationController?.add(position);
        },
        onError: (error) {
          print('Error en stream de ubicación: $error');
        },
      );
      
      print('Rastreo de ubicación iniciado');
    } catch (e) {
      print('Error al iniciar rastreo: $e');
      rethrow;
    }
  }
  
  void stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    print('Rastreo de ubicación detenido');
  }
  
  void dispose() {
    stopLocationTracking();
    _locationController?.close();
  }
}
