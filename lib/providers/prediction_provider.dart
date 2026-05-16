import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../models/prediction.dart';
import '../services/api_service.dart';

class PredictionProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  List<Prediction> _predictions = [];
  List<GrowthPrediction> _growthData = [];
  bool _isLoading = false;
  String? _errorMessage;

  PredictionProvider({required this.apiService});

  // Getters
  List<Prediction> get predictions => _predictions;
  List<GrowthPrediction> get growthData => _growthData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch predictions
  Future<void> fetchPredictions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock data for now - replace with actual API call
      _predictions = [
        Prediction(
          id: '1',
          type: 'growth',
          title: 'Growth Prediction',
          description:
              'Real-time harvest forecasting and optimization insights.',
          forecastDate: DateTime.now().add(Duration(days: 12)),
          status: 'on-track',
          accuracy: 0.98,
          suggestion: 'Increase light duration by 30 mins for optimal yield.',
          metadata: {'currentPhotonDensity': 72},
        ),
        Prediction(
          id: '2',
          type: 'health',
          title: 'Plant Health Alert',
          description: 'Potential pH fluctuation predicted.',
          forecastDate: DateTime.now().add(Duration(hours: 6)),
          status: 'warning',
          accuracy: 0.85,
          suggestion: 'Monitor pH levels closely over the next 6 hours.',
        ),
      ];

      // Mock growth data
      _growthData = [
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 6)),
          value: 20,
        ),
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 5)),
          value: 35,
        ),
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 4)),
          value: 45,
        ),
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 3)),
          value: 58,
        ),
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 2)),
          value: 72,
        ),
        GrowthPrediction(
          date: DateTime.now().subtract(Duration(days: 1)),
          value: 85,
        ),
        GrowthPrediction(date: DateTime.now(), value: 95),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error fetching predictions: $e');
      notifyListeners();
    }
  }

  // Get a single prediction
  Prediction? getPredictionById(String id) {
    try {
      return _predictions.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
