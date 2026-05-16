import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/controls_provider.dart';
import '../models/system_control.dart';

class ControlsScreen extends StatefulWidget {
  const ControlsScreen({Key? key}) : super(key: key);

  @override
  State<ControlsScreen> createState() => _ControlsScreenState();
}

class _ControlsScreenState extends State<ControlsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ControlsProvider>().fetchControls();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Controls'),
            Text(
              'Manual overrides and hardware management',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ControlsProvider>(
        builder: (context, controlsProvider, _) {
          return RefreshIndicator(
            onRefresh: () => controlsProvider.fetchControls(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // System Controls
                  Text(
                    'System Controls',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...controlsProvider.controls.map((control) {
                    return _buildControlCard(
                      context,
                      control,
                      controlsProvider,
                    );
                  }).toList(),
                  const SizedBox(height: 24),

                  // Scheduled Tasks
                  Text(
                    'Scheduled Tasks',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...controlsProvider.scheduledTasks.map((task) {
                    return _buildScheduledTaskCard(context, task);
                  }).toList(),
                  const SizedBox(height: 24),

                  // Notification History
                  Text(
                    'Notification History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._buildNotificationHistory(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildControlCard(
    BuildContext context,
    SystemControl control,
    ControlsProvider provider,
  ) {
    final icons = {
      'pump': Icons.water,
      'aerator': Icons.air,
      'light': Icons.lightbulb,
      'fan': Icons.wind_power,
      'doser': Icons.opacity,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: control.isActive ? Colors.green[100] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icons[control.type] ?? Icons.settings,
                color: control.isActive ? Colors.green[600] : Colors.grey[600],
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    control.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    control.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: control.isActive
                          ? Colors.green[600]
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: control.isActive,
              activeColor: Colors.green[600],
              onChanged: (_) {
                provider.toggleControl(control.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduledTaskCard(BuildContext context, ScheduledTask task) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.schedule, color: Colors.blue[600], size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.controlName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${task.frequency.toUpperCase()} - ${_formatTime(task.startTime)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getTaskDescription(task),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNotificationHistory() {
    final notifications = [
      (
        'Critical: pH Level Deviation',
        '2M AGO',
        Icons.error_rounded,
        Colors.red,
      ),
      (
        'Warning: Reservoir Low',
        '45M AGO',
        Icons.warning_rounded,
        Colors.orange,
      ),
      ('Cycle Completed', '3H AGO', Icons.check_circle, Colors.green),
      ('Manual Override Logged', '5H AGO', Icons.touch_app, Colors.blue),
      ('Sensor Lag Detected', '12H AGO', Icons.info_rounded, Colors.orange),
    ];

    return notifications.map((notif) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (notif.$4 as Color).withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: (notif.$4 as Color).withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(notif.$3 as IconData, color: notif.$4 as Color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notif.$1 as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                notif.$2 as String,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _getTaskDescription(ScheduledTask task) {
    if (task.status == 'pending') {
      return 'Tomorrow at ${_formatTime(task.startTime)}';
    }
    return task.status.toUpperCase();
  }
}
