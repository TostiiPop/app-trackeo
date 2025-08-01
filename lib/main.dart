import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/tracking_screen.dart';
import 'services/location_service.dart';
import 'services/data_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Rastreo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TrackingScreen(),
    );
  }
}