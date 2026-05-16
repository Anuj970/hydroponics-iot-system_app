import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  User? _currentUser;
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  ProfileProvider({required this.apiService});

  // Getters
  User? get currentUser => _currentUser;
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch current user profile
  Future<void> fetchCurrentUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock data - replace with actual API call
      _currentUser = User(
        id: '1',
        name: 'Alex Grower',
        email: 'alex.grower@hydropro.tech',
        role: 'admin',
        status: 'active',
        avatar: null,
        createdAt: DateTime.now().subtract(Duration(days: 365)),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error fetching current user: $e');
      notifyListeners();
    }
  }

  // Fetch all users (admin only)
  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock data - replace with actual API call
      _users = [
        User(
          id: '1',
          name: 'Elena Martinez',
          email: 'elena.martinez@hydropro.con',
          role: 'admin',
          status: 'active',
          createdAt: DateTime.now().subtract(Duration(days: 180)),
        ),
        User(
          id: '2',
          name: 'Julian Webb',
          email: 'jwebb@sensorfabs.io',
          role: 'viewer',
          status: 'inactive',
          createdAt: DateTime.now().subtract(Duration(days: 120)),
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error fetching users: $e');
      notifyListeners();
    }
  }

  // Update current user profile
  Future<void> updateProfile(User user) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock API call
      await Future.delayed(Duration(milliseconds: 500));
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error updating profile: $e');
      notifyListeners();
    }
  }

  // Change password
  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock API call
      await Future.delayed(Duration(milliseconds: 500));
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error changing password: $e');
      notifyListeners();
      return false;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
