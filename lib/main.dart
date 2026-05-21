import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/ugrow_app.dart';
import 'core/database/hive_database.dart';
import 'features/data/app_data_provider.dart';
import 'features/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = HiveDatabase();
  await database.initialize();

  final dataProvider = AppDataProvider(database);
  await dataProvider.load();

  final themeController = ThemeController(database);
  await themeController.load();

  runApp(
    MultiProvider(
      providers: [
        Provider<HiveDatabase>.value(value: database),
        ChangeNotifierProvider<AppDataProvider>.value(value: dataProvider),
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
      ],
      child: const UGrowApp(),
    ),
  );
}
