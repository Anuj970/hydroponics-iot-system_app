import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final Logger logger = Logger();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initialize() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        onDidReceiveLocalNotification: _onDidReceiveLocalNotification,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      );

      logger.i('Notification service initialized');
    } catch (e) {
      logger.e('Notification initialization error: $e');
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      const AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
        'hydroponics_channel',
        'Hydroponics Notifications',
        importance: Importance.high,
        priority: Priority.high,
      );

      const DarwinNotificationDetails darwinNotificationDetails =
          DarwinNotificationDetails();

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: darwinNotificationDetails,
      );

      await _flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        notificationDetails,
        payload: payload,
      );
    } catch (e) {
      logger.e('Show notification error: $e');
    }
  }

  static void _onDidReceiveLocalNotification(
    int id,
    String? title,
    String? body,
    String? payload,
  ) {
    // Handle notification
  }

  static void _onDidReceiveNotificationResponse(
    NotificationResponse notificationResponse,
  ) {
    // Handle notification tap
  }

  // Specific notification methods
  Future<void> notifySensorAlert(String sensorType, double value, String unit) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch.hashCode,
      title: '⚠️ Sensor Alert',
      body: '$sensorType: $value$unit - Check readings!',
      payload: 'sensor_alert_$sensorType',
    );
  }

  Future<void> notifyRelayToggled(String relayName, bool isOn) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch.hashCode,
      title: '🔄 Relay Changed',
      body: '$relayName has been ${isOn ? 'turned ON' : 'turned OFF'}',
      payload: 'relay_toggle_$relayName',
    );
  }

  Future<void> notifySystemStatus(String message) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch.hashCode,
      title: '📊 System Status',
      body: message,
      payload: 'system_status',
    );
  }
}
