import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/sensor_data.dart';

class SensorService {
  StreamController<SensorData>? _sensorController;
  Stream<SensorData>? _sensorStream;

  StreamSubscription? _accelerometerSubscription;
  StreamSubscription? _gyroscopeSubscription;
  StreamSubscription? _magnetometerSubscription;

  SensorData _currentSensorData = SensorData();

  Stream<SensorData> get sensorStream => _sensorStream!;

  Future<void> initialize() async {
    _sensorController = StreamController<SensorData>.broadcast();
    _sensorStream = _sensorController!.stream;

    _startSensorTracking();
  }

  void _startSensorTracking() {
    // Acelerómetro - para detectar movimiento
    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      _currentSensorData.accelerometerX = event.x;
      _currentSensorData.accelerometerY = event.y;
      _currentSensorData.accelerometerZ = event.z;
      _currentSensorData.timestamp = DateTime.now();
      _emitSensorData();
    });

    // Giroscopio - para detectar rotación/orientación
    _gyroscopeSubscription = gyroscopeEvents.listen((GyroscopeEvent event) {
      _currentSensorData.gyroscopeX = event.x;
      _currentSensorData.gyroscopeY = event.y;
      _currentSensorData.gyroscopeZ = event.z;
      _currentSensorData.timestamp = DateTime.now();
      _emitSensorData();
    });

    // Magnetómetro - para orientación precisa
    _magnetometerSubscription = magnetometerEvents.listen((MagnetometerEvent event) {
      _currentSensorData.magnetometerX = event.x;
      _currentSensorData.magnetometerY = event.y;
      _currentSensorData.magnetometerZ = event.z;
      _currentSensorData.timestamp = DateTime.now();
      _emitSensorData();
    });
  }

  void _emitSensorData() {
    _sensorController?.add(_currentSensorData.copy());
  }

  void dispose() {
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _magnetometerSubscription?.cancel();
    _sensorController?.close();
  }
}