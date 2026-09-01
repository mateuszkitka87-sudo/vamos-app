import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_app/models/task_view_mode.dart';

/// Local app preferences (UI only — no backend).
class AppSettingsStore extends ChangeNotifier {
  AppSettingsStore._();

  static final AppSettingsStore shared = AppSettingsStore._();

  static const String _taskViewModeKey = 'task_view_mode';
  static const String _homeTaskOrderKey = 'home_task_order';

  TaskViewMode _taskViewMode = TaskViewMode.comfortable;
  List<String> _homeTaskOrder = <String>[];
  bool _loaded = false;

  TaskViewMode get taskViewMode => _taskViewMode;

  List<String> get homeTaskOrder => List<String>.unmodifiable(_homeTaskOrder);

  bool get isLoaded => _loaded;

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _taskViewMode = TaskViewModeX.fromStorage(prefs.getString(_taskViewModeKey));
    _homeTaskOrder = prefs.getStringList(_homeTaskOrderKey) ?? <String>[];
    _loaded = true;
    notifyListeners();
  }

  Future<void> setTaskViewMode(TaskViewMode mode) async {
    if (_taskViewMode == mode) {
      return;
    }
    _taskViewMode = mode;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_taskViewModeKey, mode.storageValue);
  }

  Future<void> setHomeTaskOrder(List<String> ids) async {
    _homeTaskOrder = List<String>.from(ids);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_homeTaskOrderKey, _homeTaskOrder);
  }
}
