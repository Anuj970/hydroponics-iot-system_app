class SensorReading {
  final String id;
  final String sensorType; // moisture, pH, temperature
  final double value;
  final DateTime timestamp;
  final String unit; // %, pH, °C

  SensorReading({
    required this.id,
    required this.sensorType,
    required this.value,
    required this.timestamp,
    required this.unit,
  });

  factory SensorReading.fromJson(Map<String, dynamic> json) {
    return SensorReading(
      id: json['id'] ?? '',
      sensorType: json['sensorType'] ?? json['name'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toString()),
      unit: json['unit'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sensorType': sensorType,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
      'unit': unit,
    };
  }
}

class Relay {
  final String id;
  final String name;
  final bool isActive;
  final DateTime lastToggled;

  Relay({
    required this.id,
    required this.name,
    required this.isActive,
    required this.lastToggled,
  });

  factory Relay.fromJson(Map<String, dynamic> json) {
    return Relay(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      isActive: json['isActive'] ?? false,
      lastToggled: DateTime.parse(json['lastToggled'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isActive': isActive,
      'lastToggled': lastToggled.toIso8601String(),
    };
  }
}
