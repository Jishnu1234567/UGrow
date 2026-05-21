import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ugrow/app/ugrow_app.dart';
import 'package:ugrow/core/database/hive_database.dart';
import 'package:ugrow/features/data/app_data_provider.dart';
import 'package:ugrow/features/theme/theme_controller.dart';

void main() {
  testWidgets('UGrow shell renders premium dashboard', (tester) async {
    final database = HiveDatabase();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<HiveDatabase>.value(value: database),
          ChangeNotifierProvider<AppDataProvider>(
            create: (_) => AppDataProvider(database),
          ),
          ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(database),
          ),
        ],
        child: const UGrowApp(),
      ),
    );

    expect(find.text('UGROW'), findsOneWidget);
    expect(find.text('DAILY CALORIE BUDGET'), findsOneWidget);
    expect(find.text('DASHBOARD'), findsOneWidget);
  });
}
