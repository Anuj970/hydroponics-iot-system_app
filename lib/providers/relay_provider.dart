import 'package:flutter/material.dart';
import 'dart:async';
import 'package:logger/logger.dart';
import '../models/sensor.dart';
import '../services/api_service.dart';

class RelayProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  List<Relay> _relays = [];
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _timer;

  RelayProvider({required this.apiService});

  // Getters
  List<Relay> get relays => _relays;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Start polling every 3 seconds for realtime updates
  void startRealtimeUpdates() {
    _timer?.cancel();
    fetchRelays();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        _relays = await apiService.getRelays();
        _errorMessage = null;
        notifyListeners();
      } catch (e) {
        logger.e('Error polling relays: $e');
      }
    });
  }

  // Stop polling
  void stopRealtimeUpdates() {
    _timer?.cancel();
    _timer = null;
  }

  // Fetch all relays
  Future<void> fetchRelays() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _relays = await apiService.getRelays();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Fetch relays error: $e');
      notifyListeners();
    }
  }

  // Toggle relay state
  Future<bool> toggleRelay(String relayId, bool newState) async {
    try {
      final updatedRelay = await apiService.toggleRelay(relayId, newState);
      
      // Update local relay
      final index = _relays.indexWhere((r) => r.id == relayId);
      if (index != -1) {
        _relays[index] = updatedRelay;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      logger.e('Toggle relay error: $e');
      notifyListeners();
      return false;
    }
  }

  // Get relay by ID
  Relay? getRelayById(String relayId) {
    try {
      return _relays.firstWhere((r) => r.id == relayId);
    } catch (e) {
      return null;
    }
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
