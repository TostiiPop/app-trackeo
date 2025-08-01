import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/location_constants.dart';

class LocationInfoScreen extends StatefulWidget {
  @override
  _LocationInfoScreenState createState() => _LocationInfoScreenState();
}

class _LocationInfoScreenState extends State<LocationInfoScreen> {
  GoogleMapController? _mapController;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Información de Ubicación'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // Información de la dirección
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[50]!, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'Ubicación Base',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _buildInfoCard('🏠 Dirección', LocationConstants.baseAddress),
                _buildInfoCard('📮 Código Postal', LocationConstants.basePostalCode),
                _buildInfoCard('🏙️ Ciudad', LocationConstants.baseCity),
                _buildInfoCard('🌐 Coordenadas', 
                  '${LocationConstants.baseLocation.latitude.toStringAsFixed(6)}, '
                  '${LocationConstants.baseLocation.longitude.toStringAsFixed(6)}'),
              ],
            ),
          ),
          // Mapa
          Expanded(
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    _mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: LocationConstants.baseLocation,
                    zoom: 17,
                  ),
                  markers: {
                    Marker(
                      markerId: MarkerId('base'),
                      position: LocationConstants.baseLocation,
                      infoWindow: InfoWindow(
                        title: '🏠 Ubicación Base',
                        snippet: LocationConstants.fullAddress,
                      ),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                    ),
                    // Agregar marcadores de ubicaciones cercanas
                    ...LocationConstants.nearbyLocations.entries.map(
                      (entry) => Marker(
                        markerId: MarkerId(entry.key),
                        position: entry.value,
                        infoWindow: InfoWindow(
                          title: entry.key,
                          snippet: 'Ubicación de referencia',
                        ),
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                      ),
                    ),
                  },
                  mapType: MapType.normal,
                ),
              ),
            ),
          ),
          // Ubicaciones cercanas
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📍 Ubicaciones de Referencia Cercanas:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                SizedBox(height: 12),
                ...LocationConstants.nearbyLocations.entries.map(
                  (entry) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.place, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Text(
                          '${LocationConstants.distanceFromBase(entry.value).toStringAsFixed(0)}m',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoCard(String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.blue[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
