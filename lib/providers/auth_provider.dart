import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  String? _userId;
  String? _email;
  String? _authToken;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  AuthProvider({required this.apiService});

  // Getters
  String? get userId => _userId;
  String? get email => _email;
  String? get authToken => _authToken;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;

  // Login method
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiService.login(email, password);
      _authToken = response['token'];
      _userId = response['userId'];
      _email = email;
      _isAuthenticated = true;
      apiService.setAuthToken(_authToken!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Login error: $e');
      notifyListeners();
      return false;
    }
  }

  // Signup method
  Future<bool> signup(String email, String password, String name) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiService.signup(email, password, name);
      _authToken = response['token'];
      _userId = response['userId'];
      _email = email;
      _isAuthenticated = true;
      apiService.setAuthToken(_authToken!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Signup error: $e');
      notifyListeners();
      return false;
    }
  }

  // Logout method
  void logout() {
    _userId = null;
    _email = null;
    _authToken = null;
    _isAuthenticated = false;
    _errorMessage = null;
    apiService.setAuthToken('');
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
