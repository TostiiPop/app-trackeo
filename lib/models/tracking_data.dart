import 'dart:math' as math;
import 'sensor_data.dart';

class LocationPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class TrackingData {
  final String userId;
  final String orderId;
  final DateTime startTime;
  DateTime? endTime;

  List<LocationPoint> locationPoints = [];
  List<SensorData> sensorData = [];

  TrackingData({
    required this.userId,
    required this.orderId,
    required this.startTime,
    this.endTime,
  });

  void addLocationPoint(double latitude, double longitude) {
    locationPoints.add(LocationPoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime.now(),
    ));
  }

  void addSensorData(SensorData data) {
    sensorData.add(data);
  }

  double getTotalDistance() {
    if (locationPoints.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 1; i < locationPoints.length; i++) {
      final prev = locationPoints[i - 1];
      final current = locationPoints[i];

      // Fórmula de Haversine para calcular distancia
      const double earthRadius = 6371000; // metros
      final double lat1Rad = prev.latitude * (math.pi / 180);
      final double lat2Rad = current.latitude * (math.pi / 180);
      final double deltaLatRad = (current.latitude - prev.latitude) * (math.pi / 180);
      final double deltaLonRad = (current.longitude - prev.longitude) * (math.pi / 180);

      final double a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
          math.cos(lat1Rad) * math.cos(lat2Rad) *
              math.sin(deltaLonRad / 2) * math.sin(deltaLonRad / 2);
      final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

      totalDistance += earthRadius * c;
    }

    return totalDistance;
  }

  Duration getTotalDuration() {
    if (endTime == null) return DateTime.now().difference(startTime);
    return endTime!.difference(startTime);
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'orderId': orderId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'locationPoints': locationPoints.map((point) => point.toJson()).toList(),
      'sensorData': sensorData.map((data) => data.toJson()).toList(),
      'totalDistance': getTotalDistance(),
      'totalDuration': getTotalDuration().inSeconds,
    };
  }

  factory TrackingData.fromJson(Map<String, dynamic> json) {
    final trackingData = TrackingData(
      userId: json['userId'],
      orderId: json['orderId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    );

    if (json['locationPoints'] != null) {
      trackingData.locationPoints = (json['locationPoints'] as List)
          .map((point) => LocationPoint.fromJson(point))
          .toList();
    }

    if (json['sensorData'] != null) {
      trackingData.sensorData = (json['sensorData'] as List)
          .map((data) => SensorData.fromJson(data))
          .toList();
    }

    return trackingData;
  }
}