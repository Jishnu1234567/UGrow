import 'package:hive_flutter/hive_flutter.dart';

import 'hive_boxes.dart';

class HiveDatabase {
  bool _initialized = false;

  Box<Map<dynamic, dynamic>> get foodLogs => Hive.box(HiveBoxes.foodLogs);
  Box<Map<dynamic, dynamic>> get workouts => Hive.box(HiveBoxes.workouts);
  Box<Map<dynamic, dynamic>> get weightHistory =>
      Hive.box(HiveBoxes.weightHistory);
  Box<dynamic> get settings => Hive.box(HiveBoxes.settings);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map<dynamic, dynamic>>(HiveBoxes.foodLogs),
      Hive.openBox<Map<dynamic, dynamic>>(HiveBoxes.workouts),
      Hive.openBox<Map<dynamic, dynamic>>(HiveBoxes.weightHistory),
      Hive.openBox<dynamic>(HiveBoxes.settings),
    ]);
    _initialized = true;
  }
}
