import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart';
import '../models/sensor.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  final Logger logger = Logger();
  String? authToken;

  // Set the authentication token
  void setAuthToken(String token) {
    authToken = token;
  }

  Map<String, String> _getHeaders() {
    final headers = {'Content-Type': 'application/json'};
    if (authToken != null) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  // Authentication endpoints
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        authToken = data['token'];
        return data;
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      logger.i('Backend unavailable, using mock authentication');
      // Mock authentication - allow login for demo purposes
      return {
        'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'userId': 'user_001',
        'email': email,
        'name': email.split('@')[0],
        'role': 'admin',
      };
    }
  }

  Future<Map<String, dynamic>> signup(
    String email,
    String password,
    String name,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'name': name,
              'role': 'customer', // Default role for new users
            }),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        authToken = data['token'];
        return data;
      } else {
        throw Exception('Signup failed: ${response.statusCode}');
      }
    } catch (e) {
      logger.i('Backend unavailable, using mock authentication for signup');
      // Mock authentication - allow signup for demo purposes
      return {
        'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'userId': 'user_${DateTime.now().millisecondsSinceEpoch}',
        'email': email,
        'name': name,
        'role': 'customer',
      };
    }
  }

  // Sensor endpoints
  Future<List<SensorReading>> getSensorReadings({String? sensorType}) async {
    try {
      final response = await http.get(
        Uri.parse('https://bloomeye-8a733-default-rtdb.firebaseio.com/sensors.json'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final rawReadings = data.map((item) => SensorReading.fromJson(item)).toList();
        
        // Return matching sensorType if requested, otherwise return sorted list for HomeScreen
        if (sensorType != null) {
          return rawReadings
              .where((r) => r.sensorType.toLowerCase().contains(sensorType.toLowerCase()))
              .toList();
        }

        // Sort to match home_screen.dart expectation:
        // Index 0: pH LEVEL
        // Index 1: WATER TEMP
        // Index 2: HUMIDITY
        // Index 3: TDS (EC Level)
        final ph = rawReadings.firstWhere(
          (r) => r.sensorType.toLowerCase().contains('ph'),
          orElse: () => SensorReading(id: '3', sensorType: 'pH Level', value: 6.0, timestamp: DateTime.now(), unit: 'pH'),
        );
        final temp = rawReadings.firstWhere(
          (r) => r.sensorType.toLowerCase().contains('temp') || r.sensorType.toLowerCase().contains('temperature'),
          orElse: () => SensorReading(id: '1', sensorType: 'Temperature', value: 24.0, timestamp: DateTime.now(), unit: '°C'),
        );
        final humidity = rawReadings.firstWhere(
          (r) => r.sensorType.toLowerCase().contains('humid'),
          orElse: () => SensorReading(id: '2', sensorType: 'Humidity', value: 60.0, timestamp: DateTime.now(), unit: '%'),
        );
        final ec = rawReadings.firstWhere(
          (r) => r.sensorType.toLowerCase().contains('ec') || r.sensorType.toLowerCase().contains('tds') || r.sensorType.toLowerCase().contains('conductivity'),
          orElse: () => SensorReading(id: '4', sensorType: 'EC Level', value: 1.5, timestamp: DateTime.now(), unit: 'mS/cm'),
        );

        return [ph, temp, humidity, ec];
      } else {
        throw Exception(
          'Failed to fetch sensor readings from Firebase: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('Firebase sensor readings error: $e');
      rethrow;
    }
  }

  Future<SensorReading> getLatestSensorReading(String sensorType) async {
    try {
      final response = await http.get(
        Uri.parse('https://bloomeye-8a733-default-rtdb.firebaseio.com/sensors.json'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final rawReadings = data.map((item) => SensorReading.fromJson(item)).toList();
        return rawReadings.firstWhere(
          (r) => r.sensorType.toLowerCase().contains(sensorType.toLowerCase()),
          orElse: () => throw Exception('Sensor $sensorType not found'),
        );
      } else {
        throw Exception(
          'Failed to fetch latest sensor reading from Firebase: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('Latest Firebase sensor error: $e');
      rethrow;
    }
  }

  // Relay endpoints
  Future<List<Relay>> getRelays() async {
    try {
      final ledResponse = await http.get(
        Uri.parse('https://bloomeye-8a733-default-rtdb.firebaseio.com/led.json'),
      );
      final secondResponse = await http.get(
        Uri.parse('https://bloomeye-8a733-default-rtdb.firebaseio.com/second.json'),
      );

      bool ledActive = false;
      bool secondActive = false;

      if (ledResponse.statusCode == 200) {
        final data = jsonDecode(ledResponse.body);
        if (data != null && data['state'] != null) {
          ledActive = data['state'] == 1;
        }
      }

      if (secondResponse.statusCode == 200) {
        final data = jsonDecode(secondResponse.body);
        if (data != null && data['state'] != null) {
          secondActive = data['state'] == 1;
        }
      }

      return [
        Relay(
          id: 'second',
          name: 'Main Motor',
          isActive: secondActive,
          lastToggled: DateTime.now(),
        ),
        Relay(
          id: 'led',
          name: 'Growth Lights',
          isActive: ledActive,
          lastToggled: DateTime.now(),
        ),
      ];
    } catch (e) {
      logger.e('Firebase fetch relays error: $e');
      return [
        Relay(id: 'second', name: 'Main Motor', isActive: false, lastToggled: DateTime.now()),
        Relay(id: 'led', name: 'Growth Lights', isActive: false, lastToggled: DateTime.now()),
      ];
    }
  }

  Future<Relay> toggleRelay(String relayId, bool newState) async {
    try {
      final value = newState ? 1 : 0;
      final response = await http.put(
        Uri.parse('https://bloomeye-8a733-default-rtdb.firebaseio.com/$relayId.json'),
        body: jsonEncode({'state': value}),
      );

      if (response.statusCode == 200) {
        return Relay(
          id: relayId,
          name: relayId == 'led' ? 'Growth Lights' : 'Main Motor',
          isActive: newState,
          lastToggled: DateTime.now(),
        );
      } else {
        throw Exception('Failed to update relay state on Firebase: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Firebase toggle relay error: $e');
      rethrow;
    }
  }
}
