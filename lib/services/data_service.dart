import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/tracking_data.dart';

class DataService {
  String? _dataPath;

  Future<void> initialize() async {
    final directory = await getApplicationDocumentsDirectory();
    _dataPath = '${directory.path}/tracking_data';

    // Crear directorio si no existe
    final dir = Directory(_dataPath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  Future<void> saveTrackingData(TrackingData data) async {
    if (_dataPath == null) return;

    final fileName = '${data.userId}_${data.orderId}_${data.startTime.millisecondsSinceEpoch}.json';
    final file = File('$_dataPath/$fileName');

    final jsonData = jsonEncode(data.toJson());
    await file.writeAsString(jsonData);
  }

  Future<List<TrackingData>> loadAllTrackingData() async {
    if (_dataPath == null) return [];

    final dir = Directory(_dataPath!);
    final files = await dir.list().where((entity) => entity is File && entity.path.endsWith('.json')).toList();

    List<TrackingData> trackingDataList = [];

    for (FileSystemEntity file in files) {
      try {
        final content = await File(file.path).readAsString();
        final jsonData = jsonDecode(content);
        trackingDataList.add(TrackingData.fromJson(jsonData));
      } catch (e) {
        print('Error al cargar archivo ${file.path}: $e');
      }
    }

    return trackingDataList;
  }

  Future<TrackingData?> loadTrackingData(String userId, String orderId) async {
    final allData = await loadAllTrackingData();

    try {
      return allData.firstWhere(
            (data) => data.userId == userId && data.orderId == orderId,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteTrackingData(String userId, String orderId, DateTime startTime) async {
    if (_dataPath == null) return;

    final fileName = '${userId}_${orderId}_${startTime.millisecondsSinceEpoch}.json';
    final file = File('$_dataPath/$fileName');

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<List<String>> getDataFilesList() async {
    if (_dataPath == null) return [];

    final dir = Directory(_dataPath!);
    final files = await dir.list().where((entity) => entity is File && entity.path.endsWith('.json')).toList();

    return files.map((file) => file.path.split('/').last).toList();
  }
}