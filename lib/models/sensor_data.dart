import 'dart:math' as math;

class SensorData {
  double accelerometerX = 0.0;
  double accelerometerY = 0.0;
  double accelerometerZ = 0.0;
  
  double gyroscopeX = 0.0;
  double gyroscopeY = 0.0;
  double gyroscopeZ = 0.0;
  
  double magnetometerX = 0.0;
  double magnetometerY = 0.0;
  double magnetometerZ = 0.0;
  
  DateTime timestamp = DateTime.now();
  
  SensorData();
  
  SensorData copy() {
    final copy = SensorData();
    copy.accelerometerX = accelerometerX;
    copy.accelerometerY = accelerometerY;
    copy.accelerometerZ = accelerometerZ;
    copy.gyroscopeX = gyroscopeX;
    copy.gyroscopeY = gyroscopeY;
    copy.gyroscopeZ = gyroscopeZ;
    copy.magnetometerX = magnetometerX;
    copy.magnetometerY = magnetometerY;
    copy.magnetometerZ = magnetometerZ;
    copy.timestamp = timestamp;
    return copy;
  }
  
  // Calcular la magnitud del movimiento
  double getMovementMagnitude() {
    return math.sqrt(accelerometerX * accelerometerX + 
                     accelerometerY * accelerometerY + 
                     accelerometerZ * accelerometerZ);
  }
  
  // Calcular la orientación aproximada
  double getOrientation() {
    return (gyroscopeX.abs() + gyroscopeY.abs() + gyroscopeZ.abs());
  }
  
  // Calcular el ángulo de inclinación usando el acelerómetro
  double getTiltAngle() {
    return math.atan2(accelerometerY, accelerometerZ) * (180 / math.pi);
  }
  
  // Calcular la orientación del dispositivo usando magnetómetro
  double getCompassHeading() {
    return math.atan2(magnetometerY, magnetometerX) * (180 / math.pi);
  }
  
  Map<String, dynamic> toJson() {
    return {
      'accelerometerX': accelerometerX,
      'accelerometerY': accelerometerY,
      'accelerometerZ': accelerometerZ,
      'gyroscopeX': gyroscopeX,
      'gyroscopeY': gyroscopeY,
      'gyroscopeZ': gyroscopeZ,
      'magnetometerX': magnetometerX,
      'magnetometerY': magnetometerY,
      'magnetometerZ': magnetometerZ,
      'timestamp': timestamp.toIso8601String(),
      'movementMagnitude': getMovementMagnitude(),
      'orientation': getOrientation(),
      'tiltAngle': getTiltAngle(),
      'compassHeading': getCompassHeading(),
    };
  }
  
  factory SensorData.fromJson(Map<String, dynamic> json) {
    final sensorData = SensorData();
    sensorData.accelerometerX = json['accelerometerX']?.toDouble() ?? 0.0;
    sensorData.accelerometerY = json['accelerometerY']?.toDouble() ?? 0.0;
    sensorData.accelerometerZ = json['accelerometerZ']?.toDouble() ?? 0.0;
    sensorData.gyroscopeX = json['gyroscopeX']?.toDouble() ?? 0.0;
    sensorData.gyroscopeY = json['gyroscopeY']?.toDouble() ?? 0.0;
    sensorData.gyroscopeZ = json['gyroscopeZ']?.toDouble() ?? 0.0;
    sensorData.magnetometerX = json['magnetometerX']?.toDouble() ?? 0.0;
    sensorData.magnetometerY = json['magnetometerY']?.toDouble() ?? 0.0;
    sensorData.magnetometerZ = json['magnetometerZ']?.toDouble() ?? 0.0;
    sensorData.timestamp = DateTime.parse(json['timestamp']);
    return sensorData;
  }
}
