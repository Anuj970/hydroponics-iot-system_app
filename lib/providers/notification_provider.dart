import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../models/notification.dart';
import '../services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  NotificationProvider({required this.apiService});

  // Getters
  List<AppNotification> get notifications => _notifications;
  List<AppNotification> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => unreadNotifications.length;

  // Fetch notifications
  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock data for now
      _notifications = [
        AppNotification(
          id: '1',
          title: 'Critical: pH Level Deviation',
          description:
              'The pH level in Reservoir A dropped below the threshold of 5.5. Auto-correction has been initiated.',
          type: 'critical',
          timestamp: DateTime.now().subtract(Duration(minutes: 120)),
          isRead: false,
        ),
        AppNotification(
          id: '2',
          title: 'Warning: Reservoir Low',
          description:
              'Nutrient solution in Reservoir B is at 15%. Refill is recommended within the next 24 hours.',
          type: 'warning',
          timestamp: DateTime.now().subtract(Duration(minutes: 720)),
          isRead: false,
        ),
        AppNotification(
          id: '3',
          title: 'Cycle Completed',
          description:
              'Scheduled lighting cycle ended successfully at 08:45 AM today.',
          type: 'success',
          timestamp: DateTime.now().subtract(Duration(hours: 3)),
          isRead: true,
        ),
        AppNotification(
          id: '4',
          title: 'Manual Override Logged',
          description:
              'User manually activated \'Oxygen Aerator\' via the remote dashboard for a duration of 30 minutes.',
          type: 'info',
          timestamp: DateTime.now().subtract(Duration(hours: 5)),
          isRead: true,
        ),
        AppNotification(
          id: '5',
          title: 'Sensor Lag Detected',
          description:
              'Humidity sensor 03 reported intermittent connectivity issues. Data may be slightly delayed.',
          type: 'warning',
          timestamp: DateTime.now().subtract(Duration(hours: 12)),
          isRead: true,
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error fetching notifications: $e');
      notifyListeners();
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = _notifications[index];
        _notifications[index] = AppNotification(
          id: notification.id,
          title: notification.title,
          description: notification.description,
          type: notification.type,
          timestamp: notification.timestamp,
          isRead: true,
          metadata: notification.metadata,
        );
        notifyListeners();
      }
    } catch (e) {
      logger.e('Error marking notification as read: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAll() async {
    try {
      _notifications.clear();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      logger.e('Error clearing notifications: $e');
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
