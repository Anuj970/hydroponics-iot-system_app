import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../models/system_control.dart';
import '../services/api_service.dart';

class ControlsProvider extends ChangeNotifier {
  final ApiService apiService;
  final Logger logger = Logger();

  List<SystemControl> _controls = [];
  List<ScheduledTask> _scheduledTasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  ControlsProvider({required this.apiService});

  // Getters
  List<SystemControl> get controls => _controls;
  List<ScheduledTask> get scheduledTasks => _scheduledTasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch system controls
  Future<void> fetchControls() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Mock data for now - replace with actual API call
      _controls = [
        SystemControl(
          id: '1',
          name: 'Water Pump',
          type: 'pump',
          isActive: true,
          status: 'active',
          lastActivated: DateTime.now().subtract(Duration(minutes: 5)),
        ),
        SystemControl(
          id: '2',
          name: 'Oxygen Aerator',
          type: 'aerator',
          isActive: true,
          status: 'active',
          lastActivated: DateTime.now().subtract(Duration(minutes: 2)),
        ),
        SystemControl(
          id: '3',
          name: 'Nutrient Doser',
          type: 'doser',
          isActive: false,
          status: 'standby',
        ),
        SystemControl(
          id: '4',
          name: 'Ventilation Fans',
          type: 'fan',
          isActive: true,
          status: 'active',
          lastActivated: DateTime.now().subtract(Duration(minutes: 10)),
        ),
      ];

      // Mock scheduled tasks
      _scheduledTasks = [
        ScheduledTask(
          id: '1',
          controlId: '1',
          controlName: 'LED Growth Lights',
          frequency: 'daily',
          startTime: DateTime.now().add(Duration(hours: 2, minutes: 30)),
          endTime: DateTime.now().add(Duration(hours: 14, minutes: 30)),
          status: 'active',
        ),
        ScheduledTask(
          id: '2',
          controlId: '3',
          controlName: 'Next Nutrient Cycle',
          frequency: 'once',
          startTime: DateTime.now().add(Duration(days: 1, hours: -2)),
          endTime: DateTime.now().add(Duration(days: 1)),
          status: 'pending',
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      logger.e('Error fetching controls: $e');
      notifyListeners();
    }
  }

  // Toggle control
  Future<void> toggleControl(String controlId) async {
    try {
      final index = _controls.indexWhere((c) => c.id == controlId);
      if (index != -1) {
        final control = _controls[index];
        // Mock API call
        await Future.delayed(Duration(milliseconds: 500));

        _controls[index] = SystemControl(
          id: control.id,
          name: control.name,
          type: control.type,
          isActive: !control.isActive,
          status: !control.isActive ? 'active' : 'standby',
          lastActivated: !control.isActive
              ? DateTime.now()
              : control.lastActivated,
          metadata: control.metadata,
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      logger.e('Error toggling control: $e');
      notifyListeners();
    }
  }

  // Get control by ID
  SystemControl? getControlById(String id) {
    try {
      return _controls.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
