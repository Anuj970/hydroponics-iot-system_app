import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/relay_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<SensorProvider>().startRealtimeUpdates();
      context.read<RelayProvider>().startRealtimeUpdates();
      context.read<ProfileProvider>().fetchCurrentUser();
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  @override
  void dispose() {
    context.read<SensorProvider>().stopRealtimeUpdates();
    context.read<RelayProvider>().stopRealtimeUpdates();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydroponics Pro'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                  ),
                  if (notifProvider.notifications.isNotEmpty)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Section
            Consumer<ProfileProvider>(
              builder: (context, profileProvider, _) {
                final user = profileProvider.currentUser;
                final userName = user?.name.split(' ')[0] ?? 'Grower';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $userName!',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'All systems optimal',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Sensor Readings
            Consumer<SensorProvider>(
              builder: (context, sensorProvider, _) {
                final readings = sensorProvider.sensorReadings;

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _SensorCard(
                      title: 'pH LEVEL',
                      value: readings.isNotEmpty
                          ? '${readings[0].value.toStringAsFixed(1)}'
                          : '6.2',
                      icon: Icons.science,
                      color: Colors.green,
                    ),
                    _SensorCard(
                      title: 'WATER TEMP',
                      value: readings.length > 1
                          ? '${readings[1].value.toStringAsFixed(0)}°C'
                          : '22°C',
                      icon: Icons.opacity,
                      color: Colors.blue,
                    ),
                    _SensorCard(
                      title: 'HUMIDITY',
                      value: readings.length > 2
                          ? '${readings[2].value.toStringAsFixed(0)}%'
                          : '65%',
                      icon: Icons.cloud,
                      color: Colors.green,
                    ),
                    _SensorCard(
                      title: 'TDS',
                      value: readings.length > 3
                          ? '${readings[3].value.toStringAsFixed(0)} PPH'
                          : '800 PPH',
                      icon: Icons.water_drop,
                      color: Colors.brown,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            // System Controls
            Text(
              'System Controls',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Consumer<RelayProvider>(
              builder: (context, relayProvider, _) {
                final relays = relayProvider.relays;
                if (relays.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return Column(
                  children: relays.map((relay) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ControlTile(
                        title: relay.name,
                        status: relay.isActive ? 'OPERATIONAL' : 'OFFLINE',
                        statusColor: relay.isActive ? Colors.green : Colors.grey,
                        icon: relay.id == 'led' ? Icons.light_mode : Icons.settings,
                        isActive: relay.isActive,
                        onChanged: (val) {
                          relayProvider.toggleRelay(relay.id, val);
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 32),

            // Recent Alerts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Alerts',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/notifications');
                  },
                  child: const Text('VIEW ALL'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Consumer<NotificationProvider>(
              builder: (context, notifProvider, _) {
                if (notifProvider.notifications.isEmpty) {
                  return const Text('No recent alerts');
                }

                return Column(
                  children: notifProvider.notifications.take(2).map((
                    notification,
                  ) {
                    Color alertColor = Colors.blue;
                    IconData alertIcon = Icons.info;

                    if (notification.type.toLowerCase().contains('critical') ||
                        notification.type.toLowerCase().contains('error')) {
                      alertColor = Colors.red;
                      alertIcon = Icons.warning;
                    } else if (notification.type.toLowerCase().contains(
                      'warning',
                    )) {
                      alertColor = Colors.orange;
                      alertIcon = Icons.warning_amber;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: alertColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: alertColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(alertIcon, color: alertColor, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: alertColor,
                                  ),
                                ),
                                Text(
                                  notification.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SensorCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 4)),
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              widthFactor: 0.6,
              child: Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlTile extends StatelessWidget {
  final String title;
  final String status;
  final Color statusColor;
  final IconData icon;
  final bool isActive;
  final ValueChanged<bool> onChanged;

  const _ControlTile({
    required this.title,
    required this.status,
    required this.statusColor,
    required this.icon,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey[600], size: 24),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              onChanged(!isActive);
            },
            child: Container(
              width: 50,
              height: 28,
              decoration: BoxDecoration(
                color: isActive ? Colors.green[600] : Colors.grey[300],
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: isActive
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.all(2),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
