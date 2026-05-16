# Hydroponics IoT Mobile App

A Flutter application for controlling and monitoring your hydroponics IoT system. This app provides real-time sensor readings, relay control, user authentication, and push notifications.

## Features

✨ **Core Features:**
- 🔐 User authentication (login/signup)
- 📊 Real-time sensor data monitoring (moisture, pH, temperature)
- 🔄 Remote relay control
- 🔔 Push notifications for alerts and system updates
- 📱 Responsive mobile UI
- 🔌 MQTT integration for real-time updates
- 📚 Admin dashboard

## Prerequisites

- Flutter 3.11.5 or later
- Dart SDK
- Backend server running (see setup below)
- MQTT broker (optional, for real-time updates)

## Project Structure

```
lib/
├── main.dart              # App entry point
├── models/
│   └── sensor.dart       # Data models (SensorReading, Relay)
├── services/
│   ├── api_service.dart  # HTTP API client
│   ├── mqtt_service.dart # MQTT connection service
│   └── notification_service.dart # Push notifications
├── providers/
│   ├── auth_provider.dart      # Authentication state
│   ├── sensor_provider.dart    # Sensor data state
│   └── relay_provider.dart     # Relay control state
├── screens/
│   ├── login_screen.dart       # Login page
│   ├── signup_screen.dart      # Registration page
│   └── dashboard_screen.dart   # Main dashboard
└── widgets/
    ├── sensor_card.dart        # Sensor display widget
    └── relay_card.dart         # Relay control widget
```

## Installation

### 1. Get Dependencies

```bash
cd hydroponics_mobile_app
flutter pub get
```

### 2. Configure Backend URL

Update the API base URL in `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_URL/api';
```

### 3. Configure MQTT Broker

Update the MQTT broker details in `lib/services/mqtt_service.dart`:

```dart
final String broker = 'YOUR_MQTT_BROKER_ADDRESS';
final int port = 1883;
```

## Running the App

### Web Version (Recommended for testing)
```bash
flutter run -d chrome
```

### Android
Requires Android Studio and Android SDK:
```bash
flutter run
```

### iOS
Requires Xcode (macOS only):
```bash
flutter run
```

## Backend Integration

The app expects your backend to provide these endpoints:

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/signup` - User registration

### Sensors
- `GET /api/sensors/readings` - Get all sensor readings
- `GET /api/sensors/latest/{sensorType}` - Get latest reading for a sensor

### Relays
- `GET /api/relays` - Get all relays
- `POST /api/relays/{relayId}/toggle` - Toggle relay state

## API Response Examples

### Login Response
```json
{
  "token": "jwt_token_here",
  "userId": "user_id",
  "email": "user@example.com"
}
```

### Sensor Reading
```json
{
  "id": "reading_id",
  "sensorType": "moisture",
  "value": 65.5,
  "unit": "%",
  "timestamp": "2024-05-14T10:30:00Z"
}
```

### Relay
```json
{
  "id": "relay_1",
  "name": "Pump Motor",
  "isActive": true,
  "lastToggled": "2024-05-14T10:25:00Z"
}
```

## MQTT Topics

The app subscribes to these topics for real-time updates:
- `sensors/moisture` - Moisture sensor updates
- `sensors/ph` - pH sensor updates
- `sensors/temperature` - Temperature sensor updates
- `relays/status` - Relay status updates

## State Management

The app uses **Provider** for state management with three main providers:

1. **AuthProvider** - Manages user authentication and session
2. **SensorProvider** - Manages sensor data and readings
3. **RelayProvider** - Manages relay states and controls

## Dependencies

Key packages used:
- `provider: ^6.0.0` - State management
- `http: ^1.1.0` - HTTP requests
- `mqtt_client: ^10.2.0` - MQTT client
- `firebase_core` & `firebase_auth` - Firebase integration
- `flutter_local_notifications: ^17.1.0` - Local notifications
- `logger: ^2.1.0` - Logging

## Testing

Run tests with:
```bash
flutter test
```

## Building for Release

### Web Build
```bash
flutter build web
```

### Android Build
```bash
flutter build apk --release
```

### iOS Build
```bash
flutter build ios --release
```

## Troubleshooting

### App won't connect to backend
- Ensure backend server is running
- Check API base URL configuration
- Verify network connectivity
- Check CORS settings on backend

### MQTT connection fails
- Verify MQTT broker is running
- Check broker address and port
- Ensure proper firewall settings

### Notifications not working
- For Android: Check notification permissions
- For iOS: Verify notification permissions in iOS settings
- Run `flutter clean` and rebuild

## Contributing

Feel free to submit issues and enhancement requests!

## License

MIT License - See LICENSE file for details

## Support

For issues or questions, please create an issue in the project repository.
