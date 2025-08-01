import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationConstants {
  // Ubicación base en Gustavo A. Madero
  static const LatLng baseLocation = LatLng(19.4851, -99.1069);
  
  // Información de la dirección
  static const String baseAddress = 'Av. 7a #80, Gustavo A. Madero';
  static const String basePostalCode = 'CP 07620';
  static const String baseCity = 'Ciudad de México, CDMX';
  static const String fullAddress = '$baseAddress, $basePostalCode, $baseCity';
  
  // Ubicaciones de referencia cercanas
  static const Map<String, LatLng> nearbyLocations = {
    'Metro Indios Verdes': LatLng(19.4951, -99.1196),
    'Central de Abasto GAM': LatLng(19.4789, -99.1045),
    'Parque de los Periodistas': LatLng(19.4823, -99.1089),
    'Hospital General La Villa': LatLng(19.4876, -99.1134),
  };
  
  // Configuración del mapa
  static const double defaultZoom = 16.0;
  static const double trackingZoom = 18.0;
  
  // Calcular distancia desde la base
  static double distanceFromBase(LatLng position) {
    const double earthRadius = 6371000; // metros
    final double lat1Rad = baseLocation.latitude * (3.14159 / 180);
    final double lat2Rad = position.latitude * (3.14159 / 180);
    final double deltaLatRad = (position.latitude - baseLocation.latitude) * (3.14159 / 180);
    final double deltaLonRad = (position.longitude - baseLocation.longitude) * (3.14159 / 180);
    
    final double a = (deltaLatRad / 2) * (deltaLatRad / 2) +
        (lat1Rad) * (lat2Rad) *
        (deltaLonRad / 2) * (deltaLonRad / 2);
    final double c = 2 * (a * (1 - a));
    
    return earthRadius * c;
  }
}
