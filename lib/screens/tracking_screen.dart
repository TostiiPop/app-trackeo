import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import '../services/location_service.dart';
import '../services/sensor_service.dart';
import '../services/data_service.dart';
import '../models/tracking_data.dart';
import '../services/location_constants.dart';

// Importar la nueva pantalla
import 'data_viewer_screen.dart';
import 'location_info_screen.dart';

class TrackingScreen extends StatefulWidget {
  @override
  _TrackingScreenState createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  final SensorService _sensorService = SensorService();
  final DataService _dataService = DataService();
  
  StreamSubscription? _locationSubscription;
  StreamSubscription? _sensorSubscription;
  
  LatLng? _currentPosition;
  Set<Marker> _markers = {};
  List<LatLng> _routePoints = [];
  Set<Polyline> _polylines = {};
  
  TrackingData? _currentData;
  bool _isTracking = false;
  bool _isInitialized = false;
  String _statusMessage = 'Inicializando...';
  
  // Datos del usuario y pedido con valores por defecto
  final TextEditingController _userNameController = TextEditingController(text: 'Usuario Demo');
  final TextEditingController _orderIdController = TextEditingController(text: 'PED-${DateTime.now().millisecondsSinceEpoch}');
  
  @override
  void initState() {
    super.initState();
    _initializeServices();

    // Agregar marcador de la dirección base
    _markers.add(
      Marker(
        markerId: MarkerId('base_location'),
        position: LatLng(19.4851, -99.1069),
        infoWindow: InfoWindow(
          title: 'Ubicación Base',
          snippet: 'Av. 7a #80, Gustavo A. Madero\nCP 07620, CDMX',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    );
  }
  
  Future<void> _initializeServices() async {
    try {
      setState(() {
        _statusMessage = 'Inicializando servicios...';
      });
      
      await _locationService.initialize();
      await _sensorService.initialize();
      await _dataService.initialize();
      
      // Configurar marcador base
      setState(() {
        _markers.add(
          Marker(
            markerId: MarkerId('base_location'),
            position: LocationConstants.baseLocation,
            infoWindow: InfoWindow(
              title: '🏠 Ubicación Base',
              snippet: LocationConstants.fullAddress,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      });
      
      setState(() {
        _isInitialized = true;
        _statusMessage = 'Servicios inicializados. Listo para rastrear.';
      });
      
      print('Todos los servicios inicializados correctamente');
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
      });
      print('Error al inicializar servicios: $e');
    }
  }
  
  void _startTracking() async {
    if (!_isInitialized) {
      _showSnackBar('Los servicios aún no están inicializados');
      return;
    }
    
    if (_userNameController.text.isEmpty || _orderIdController.text.isEmpty) {
      _showSnackBar('Por favor ingresa el nombre de usuario y ID del pedido');
      return;
    }
    
    try {
      setState(() {
        _isTracking = true;
        _routePoints.clear();
        _polylines.clear();
        _markers.clear();
        _statusMessage = 'Iniciando rastreo...';
      });
      
      // Crear datos de rastreo iniciales
      _currentData = TrackingData(
        userId: _userNameController.text,
        orderId: _orderIdController.text,
        startTime: DateTime.now(),
      );
      
      // Iniciar rastreo de ubicación
      await _locationService.startLocationTracking();
      
      _locationSubscription = _locationService.locationStream.listen(
        (position) {
          print('Ubicación recibida: ${position.latitude}, ${position.longitude}');
          setState(() {
            _currentPosition = LatLng(position.latitude, position.longitude);
            _routePoints.add(_currentPosition!);
            _statusMessage = 'Rastreando - Puntos: ${_routePoints.length}';
            
            // Actualizar marcador
            _markers.removeWhere((marker) => marker.markerId.value == 'current');
            _markers.add(
              Marker(
                markerId: MarkerId('current'),
                position: _currentPosition!,
                infoWindow: InfoWindow(
                  title: '📍 Ubicación Actual',
                  snippet: 'Usuario: ${_userNameController.text}\n'
                           'Pedido: ${_orderIdController.text}\n'
                           'Distancia desde base: ${LocationConstants.distanceFromBase(_currentPosition!).toStringAsFixed(0)}m',
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
              ),
            );
            
            // Actualizar ruta
            _polylines.clear();
            if (_routePoints.length > 1) {
              _polylines.add(
                Polyline(
                  polylineId: PolylineId('route'),
                  points: _routePoints,
                  color: Colors.blue,
                  width: 4,
                ),
              );
            }
            
            // Mover cámara a la ubicación actual
            _mapController?.animateCamera(
              CameraUpdate.newLatLng(_currentPosition!),
            );
          });
          
          // Actualizar datos de rastreo
          if (_currentData != null) {
            _currentData!.addLocationPoint(position.latitude, position.longitude);
            _dataService.saveTrackingData(_currentData!);
          }
        },
        onError: (error) {
          print('Error en stream de ubicación: $error');
          setState(() {
            _statusMessage = 'Error de ubicación: $error';
          });
        },
      );
      
      // Iniciar rastreo de sensores
      _sensorSubscription = _sensorService.sensorStream.listen((sensorData) {
        if (_currentData != null) {
          _currentData!.addSensorData(sensorData);
          _dataService.saveTrackingData(_currentData!);
        }
      });
      
      _showSnackBar('Rastreo iniciado correctamente');
    } catch (e) {
      setState(() {
        _isTracking = false;
        _statusMessage = 'Error al iniciar rastreo: $e';
      });
      _showSnackBar('Error al iniciar rastreo: $e');
    }
  }
  
  void _stopTracking() {
    setState(() {
      _isTracking = false;
      _statusMessage = 'Rastreo detenido';
    });
    
    _locationService.stopLocationTracking();
    _locationSubscription?.cancel();
    _sensorSubscription?.cancel();
    
    if (_currentData != null) {
      _currentData!.endTime = DateTime.now();
      _dataService.saveTrackingData(_currentData!);
      
      final distance = _currentData!.getTotalDistance();
      final duration = _currentData!.getTotalDuration();
      
      _showSnackBar(
        'Rastreo completado:\n'
        'Distancia: ${distance.toStringAsFixed(2)}m\n'
        'Duración: ${duration.inMinutes}min ${duration.inSeconds % 60}s'
      );
    }
  }
  
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 3),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rastreo en Tiempo Real'),
        backgroundColor: Colors.blue,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LocationInfoScreen()),
              );
            },
            icon: Icon(Icons.info),
            tooltip: 'Información de ubicación',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DataViewerScreen()),
              );
            },
            icon: Icon(Icons.history),
            tooltip: 'Ver historial de rastreos',
          ),
        ],
      ),
      body: Column(
        children: [
          // Panel de control
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _userNameController,
                        decoration: InputDecoration(
                          labelText: 'Nombre de Usuario',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        enabled: !_isTracking,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _orderIdController,
                        decoration: InputDecoration(
                          labelText: 'ID del Pedido',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.shopping_bag),
                        ),
                        enabled: !_isTracking,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: (_isTracking || !_isInitialized) ? null : _startTracking,
                      icon: Icon(Icons.play_arrow),
                      label: Text('Iniciar Rastreo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isTracking ? _stopTracking : null,
                      icon: Icon(Icons.stop),
                      label: Text('Detener Rastreo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isTracking ? Colors.green[100] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isTracking ? Colors.green : Colors.grey,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isTracking ? Icons.radio_button_checked : Icons.info,
                        color: _isTracking ? Colors.green : Colors.grey[600],
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage,
                          style: TextStyle(
                            color: _isTracking ? Colors.green[800] : Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Mapa
          Expanded(
            child: _currentPosition == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          _isInitialized 
                            ? 'Esperando ubicación GPS...\nAsegúrate de estar al aire libre'
                            : 'Inicializando servicios...',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : GoogleMap(
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                    initialCameraPosition: CameraPosition(
                      target: LocationConstants.baseLocation,
                      zoom: LocationConstants.defaultZoom,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    mapType: MapType.normal,
                  ),
          ),
          // Panel de información
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Información del Rastreo:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                if (_currentPosition != null) ...[
                  Text('📍 Ubicación: ${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}'),
                  Text('🛣️ Puntos de ruta: ${_routePoints.length}'),
                  if (_currentData != null) ...[
                    Text('📊 Datos de sensores: ${_currentData!.sensorData.length}'),
                    if (_routePoints.length > 1)
                      Text('📏 Distancia: ${_currentData!.getTotalDistance().toStringAsFixed(2)} metros'),
                  ],
                ] else
                  Text('Esperando datos de ubicación...'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _locationSubscription?.cancel();
    _sensorSubscription?.cancel();
    _locationService.dispose();
    _sensorService.dispose();
    _userNameController.dispose();
    _orderIdController.dispose();
    super.dispose();
  }
}
