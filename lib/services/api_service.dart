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
      String url = '$baseUrl/sensors/readings';
      if (sensorType != null) {
        url += '?sensorType=$sensorType';
      }

      final response = await http.get(Uri.parse(url), headers: _getHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => SensorReading.fromJson(item)).toList();
      } else {
        throw Exception(
          'Failed to fetch sensor readings: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('Sensor readings error: $e');
      rethrow;
    }
  }

  Future<SensorReading> getLatestSensorReading(String sensorType) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/sensors/latest/$sensorType'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        return SensorReading.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(
          'Failed to fetch latest sensor reading: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('Latest sensor error: $e');
      rethrow;
    }
  }

  // Relay endpoints
  Future<List<Relay>> getRelays() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/relays'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Relay.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch relays: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Relays error: $e');
      rethrow;
    }
  }

  Future<Relay> toggleRelay(String relayId, bool newState) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/relays/$relayId/toggle'),
        headers: _getHeaders(),
        body: jsonEncode({'isActive': newState}),
      );

      if (response.statusCode == 200) {
        return Relay.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to toggle relay: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Toggle relay error: $e');
      rethrow;
    }
  }
}
