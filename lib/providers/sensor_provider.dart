import 'package:flutter/material.dart';
import 'dart:async';
import 'package:logger/logger.dart';
import '../models/sensor.dart';
import '../services/api_service.dart';

class SensorProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  List<SensorReading> _sensorReadings = [];
  SensorReading? _moistureReading;
  SensorReading? _phReading;
  SensorReading? _temperatureReading;
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _timer;

  SensorProvider({required this.apiService});

  // Getters
  List<SensorReading> get sensorReadings => _sensorReadings;
  SensorReading? get moistureReading => _moistureReading;
  SensorReading? get phReading => _phReading;
  SensorReading? get temperatureReading => _temperatureReading;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Start polling every 3 seconds for realtime updates
  void startRealtimeUpdates({String? sensorType}) {
    _timer?.cancel();
    fetchSensorReadings(sensorType: sensorType);
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        _sensorReadings = await apiService.getSensorReadings(sensorType: sensorType);
        _errorMessage = null;
        notifyListeners();
      } catch (e) {
        logger.e('Error polling sensor readings: $e');
      }
    });
  }

  // Stop polling
  void stopRealtimeUpdates() {
    _timer?.cancel();
    _timer = null;
  }

  // Fetch all sensor readings
  Future<void> fetchSensorReadings({String? sensorType}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sensorReadings = await apiService.getSensorReadings(sensorType: sensorType);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Fetch sensor readings error: $e');
      notifyListeners();
    }
  }

  // Fetch latest readings for specific sensors
  Future<void> fetchLatestReadings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        _fetchLatestMoisture(),
        _fetchLatestPh(),
        _fetchLatestTemperature(),
      ]);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Fetch latest readings error: $e');
      notifyListeners();
    }
  }

  Future<void> _fetchLatestMoisture() async {
    try {
      _moistureReading = await apiService.getLatestSensorReading('moisture');
    } catch (e) {
      logger.e('Fetch moisture error: $e');
    }
  }

  Future<void> _fetchLatestPh() async {
    try {
      _phReading = await apiService.getLatestSensorReading('ph');
    } catch (e) {
      logger.e('Fetch pH error: $e');
    }
  }

  Future<void> _fetchLatestTemperature() async {
    try {
      _temperatureReading = await apiService.getLatestSensorReading('temperature');
    } catch (e) {
      logger.e('Fetch temperature error: $e');
    }
  }

  // Update with new reading from MQTT
  void updateSensorReading(SensorReading reading) {
    switch (reading.sensorType.toLowerCase()) {
      case 'moisture':
        _moistureReading = reading;
        break;
      case 'ph':
        _phReading = reading;
        break;
      case 'temperature':
        _temperatureReading = reading;
        break;
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopRealtimeUpdates();
    super.dispose();
  }
}
