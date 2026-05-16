class SystemControl {
  final String id;
  final String name;
  final String type; // 'pump', 'light', 'fan', 'aerator', etc.
  final bool isActive;
  final String status; // 'active', 'standby', 'offline'
  final DateTime? lastActivated;
  final Map<String, dynamic>? metadata;

  SystemControl({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    required this.status,
    this.lastActivated,
    this.metadata,
  });

  factory SystemControl.fromJson(Map<String, dynamic> json) {
    return SystemControl(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'pump',
      isActive: json['isActive'] ?? false,
      status: json['status'] ?? 'offline',
      lastActivated: json['lastActivated'] != null
          ? DateTime.parse(json['lastActivated'])
          : null,
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'isActive': isActive,
      'status': status,
      'lastActivated': lastActivated?.toIso8601String(),
      'metadata': metadata,
    };
  }
}

class ScheduledTask {
  final String id;
  final String controlId;
  final String controlName;
  final String frequency; // 'once', 'daily', 'weekly'
  final DateTime startTime;
  final DateTime endTime;
  final String status; // 'active', 'completed', 'pending'

  ScheduledTask({
    required this.id,
    required this.controlId,
    required this.controlName,
    required this.frequency,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory ScheduledTask.fromJson(Map<String, dynamic> json) {
    return ScheduledTask(
      id: json['id'] ?? '',
      controlId: json['controlId'] ?? '',
      controlName: json['controlName'] ?? '',
      frequency: json['frequency'] ?? 'once',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'controlId': controlId,
      'controlName': controlName,
      'frequency': frequency,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status,
    };
  }
}
