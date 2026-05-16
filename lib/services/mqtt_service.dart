import 'package:logger/logger.dart';

class MqttService {
  final Logger logger = Logger();
  
  bool get isConnected => false;

  Future<void> connect() async {
    logger.i('MQTT support is available in Android/iOS builds');
  }

  void listenToTopic(String topic, Function(List<dynamic>) callback) {
    // MQTT is not available in web
  }

  Future<void> publishMessage(String topic, String message) async {
    // MQTT is not available in web
  }

  void disconnect() {
    // No-op for web
  }
}
