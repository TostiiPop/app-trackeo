import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/tracking_data.dart';

class DataViewerScreen extends StatefulWidget {
  @override
  _DataViewerScreenState createState() => _DataViewerScreenState();
}

class _DataViewerScreenState extends State<DataViewerScreen> {
  final DataService _dataService = DataService();
  List<TrackingData> _trackingDataList = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    try {
      await _dataService.initialize();
      final data = await _dataService.loadAllTrackingData();
      setState(() {
        _trackingDataList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos: $e')),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Datos de Rastreo'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _trackingDataList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No hay datos de rastreo',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Inicia un rastreo para ver los datos aquí',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _trackingDataList.length,
                  itemBuilder: (context, index) {
                    final data = _trackingDataList[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text(
                          '${data.userId} - ${data.orderId}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Fecha: ${data.startTime.day}/${data.startTime.month}/${data.startTime.year} '
                          '${data.startTime.hour}:${data.startTime.minute.toString().padLeft(2, '0')}',
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('👤 Usuario:', data.userId),
                                _buildInfoRow('📦 Pedido:', data.orderId),
                                _buildInfoRow('⏰ Inicio:', _formatDateTime(data.startTime)),
                                if (data.endTime != null)
                                  _buildInfoRow('🏁 Fin:', _formatDateTime(data.endTime!)),
                                _buildInfoRow('⏱️ Duración:', _formatDuration(data.getTotalDuration())),
                                _buildInfoRow('📏 Distancia:', '${data.getTotalDistance().toStringAsFixed(2)} metros'),
                                _buildInfoRow('📍 Puntos GPS:', '${data.locationPoints.length}'),
                                _buildInfoRow('📊 Datos sensores:', '${data.sensorData.length}'),
                                SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () => _showLocationDetails(data),
                                      icon: Icon(Icons.map),
                                      label: Text('Ver Ubicaciones'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => _showSensorDetails(data),
                                      icon: Icon(Icons.sensors),
                                      label: Text('Ver Sensores'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadData,
        child: Icon(Icons.refresh),
        backgroundColor: Colors.blue,
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
  
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
           '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}:'
           '${dateTime.second.toString().padLeft(2, '0')}';
  }
  
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
  
  void _showLocationDetails(TrackingData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ubicaciones GPS'),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: data.locationPoints.length,
            itemBuilder: (context, index) {
              final point = data.locationPoints[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                title: Text('${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}'),
                subtitle: Text(_formatDateTime(point.timestamp)),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }
  
  void _showSensorDetails(TrackingData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Datos de Sensores'),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: data.sensorData.length,
            itemBuilder: (context, index) {
              final sensor = data.sensorData[index];
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Registro ${index + 1}', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('Tiempo: ${_formatDateTime(sensor.timestamp)}'),
                      Text('Movimiento: ${sensor.getMovementMagnitude().toStringAsFixed(2)}'),
                      Text('Orientación: ${sensor.getOrientation().toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
