class Prediction {
  final String id;
  final String type; // 'growth', 'harvest', 'health'
  final String title;
  final String description;
  final DateTime forecastDate;
  final String status; // 'on-track', 'warning', 'critical'
  final double accuracy;
  final String? suggestion;
  final Map<String, dynamic>? metadata;

  Prediction({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.forecastDate,
    required this.status,
    required this.accuracy,
    this.suggestion,
    this.metadata,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] ?? '',
      type: json['type'] ?? 'growth',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      forecastDate: json['forecastDate'] != null
          ? DateTime.parse(json['forecastDate'])
          : DateTime.now(),
      status: json['status'] ?? 'on-track',
      accuracy: (json['accuracy'] ?? 0).toDouble(),
      suggestion: json['suggestion'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'forecastDate': forecastDate.toIso8601String(),
      'status': status,
      'accuracy': accuracy,
      'suggestion': suggestion,
      'metadata': metadata,
    };
  }
}

class GrowthPrediction {
  final DateTime date;
  final double value; // percentage or height
  final String unit;

  GrowthPrediction({required this.date, required this.value, this.unit = '%'});
}
