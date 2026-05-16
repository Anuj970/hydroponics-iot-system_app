# 🚀 Quick Start Guide - Hydroponics Flutter App

Your Flutter app is now ready! Here's how to run it:

## ⚡ Run the Web Version (Recommended for Testing)

```bash
cd e:\Code\bloomeye\hydroponics_mobile_app
flutter run -d chrome
```

This will open your app in Chrome browser. You can test it on any device via responsive mode.

## 📋 What's Included

✅ **Authentication System**
- Login screen with email/password
- Sign-up page for new users
- Session token management

✅ **Dashboard with Real-Time Monitoring**
- Display 3 sensor types: Moisture, pH, Temperature
- Show latest readings with timestamps
- Auto-refresh capability

✅ **Relay Control**
- Grid of relay cards with toggle buttons
- Visual ON/OFF status indicators
- Real-time state updates

✅ **Advanced Features**
- MQTT integration for real-time updates
- Push notifications for alerts
- Firebase authentication support
- State management with Provider

## 🔧 Configuration Required

### 1. Update Backend URL
Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://localhost:3000/api';
// Change to your backend server address
```

### 2. Update MQTT Broker (Optional)
Edit `lib/services/mqtt_service.dart`:
```dart
final String broker = 'localhost'; // Your MQTT broker
final int port = 1883;
```

## 📱 Expected Backend Endpoints

Your backend should provide:

**Login/Signup:**
- `POST /api/auth/login` → Returns `{token, userId, email}`
- `POST /api/auth/signup` → Returns `{token, userId, email}`

**Sensors:**
- `GET /api/sensors/latest/moisture` → Returns sensor reading
- `GET /api/sensors/latest/ph` → Returns sensor reading
- `GET /api/sensors/latest/temperature` → Returns sensor reading

**Relays:**
- `GET /api/relays` → Returns array of relays
- `POST /api/relays/{id}/toggle` → Toggle relay, returns updated relay

## 🎨 App Structure

```
screens/           → UI pages (Login, Signup, Dashboard)
services/          → API, MQTT, Notifications
providers/         → State management (Auth, Sensor, Relay)
widgets/           → Reusable components (SensorCard, RelayCard)
models/            → Data structures
```

## 🧪 Testing Checklist

1. **Run web version:** `flutter run -d chrome`
2. **Test Login:** Try signing up with test credentials
3. **View Dashboard:** See sensor data and relays
4. **Toggle Relays:** Click relay cards to control them
5. **Check Notifications:** Test alert notifications

## 🐛 Troubleshooting

### Build fails?
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

### Can't connect to backend?
- Ensure backend server is running on `http://localhost:3000`
- Check network/firewall settings
- Verify API base URL in code

### App won't load sensors/relays?
- Check backend endpoints match expected format
- Verify authentication token is being sent
- Check browser console for API errors (F12)

## 📦 Next Steps

1. ✅ Run the app: `flutter run -d chrome`
2. ✅ Test with your backend server
3. ✅ Customize colors/branding in `lib/main.dart`
4. ✅ Add more features as needed
5. ✅ Build for Android/iOS when ready

## 🚢 Deployment

**Web Deployment:**
```bash
flutter build web
# Upload 'build/web' folder to hosting service
```

**Android Deployment:**
```bash
flutter build apk --release
```

**iOS Deployment:**
```bash
flutter build ios --release
```

## 📞 Need Help?

See `README_FLUTTER_APP.md` for detailed documentation.

---

**Ready to start?** Run:
```bash
cd e:\Code\bloomeye\hydroponics_mobile_app
flutter run -d chrome
```

Enjoy building! 🌿
