import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/data/app_data_provider.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/theme/theme_controller.dart';
import '../features/weight/weight_guest_screen.dart';
import '../features/workouts/workout_screen.dart';
import '../shared/ugrow_design.dart';

class UGrowApp extends StatelessWidget {
  const UGrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return MaterialApp(
      title: 'UGrow',
      debugShowCheckedModeBanner: false,
      theme: themeController.themeData,
      home: const GuestModeShell(),
    );
  }
}

class GuestModeShell extends StatefulWidget {
  const GuestModeShell({super.key});

  @override
  State<GuestModeShell> createState() => _GuestModeShellState();
}

class _GuestModeShellState extends State<GuestModeShell> {
  int _selectedIndex = 0;

  static const _screens = [
    DashboardScreen(),
    NutritionScreen(),
    WorkoutScreen(),
    WeightGuestScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<AppDataProvider>();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.show_chart, color: UGrowColors.lime, size: 25),
            const SizedBox(width: 4),
            Text(
              'UGROW',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: UGrowColors.lime,
                    fontSize: 35,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: CircleAvatar(
                radius: 15,
                backgroundColor: UGrowColors.panel2,
                child: Icon(
                  dataProvider.isGuestMode
                      ? Icons.person_outline
                      : Icons.cloud_done,
                  size: 18,
                  color: UGrowColors.muted,
                ),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: UGrowColors.border),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 860;
          if (!wide) {
            return _screens[_selectedIndex];
          }

          return Row(
            children: [
              NavigationRail(
                backgroundColor: UGrowColors.ink,
                indicatorColor: UGrowColors.lime,
                selectedIconTheme: const IconThemeData(color: Colors.black),
                selectedLabelTextStyle:
                    UGrowText.mono(context, color: UGrowColors.lime),
                unselectedLabelTextStyle:
                    UGrowText.mono(context, color: UGrowColors.muted),
                selectedIndex: _selectedIndex,
                onDestinationSelected: (value) {
                  setState(() => _selectedIndex = value);
                },
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.space_dashboard_outlined),
                    selectedIcon: Icon(Icons.space_dashboard),
                    label: Text('Dashboard'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.document_scanner_outlined),
                    selectedIcon: Icon(Icons.document_scanner),
                    label: Text('Nutrition'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.fitness_center_outlined),
                    selectedIcon: Icon(Icons.fitness_center),
                    label: Text('Workouts'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.monitor_weight_outlined),
                    selectedIcon: Icon(Icons.monitor_weight),
                    label: Text('Weight'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: _screens[_selectedIndex]),
            ],
          );
        },
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 860) {
            return const SizedBox.shrink();
          }

          return NavigationBar(
            height: 78,
            backgroundColor: UGrowColors.ink,
            indicatorColor: UGrowColors.lime,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (value) {
              setState(() => _selectedIndex = value);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.space_dashboard_outlined),
                selectedIcon: Icon(Icons.space_dashboard),
                label: 'DASHBOARD',
              ),
              NavigationDestination(
                icon: Icon(Icons.document_scanner_outlined),
                selectedIcon: Icon(Icons.document_scanner),
                label: 'LOG',
              ),
              NavigationDestination(
                icon: Icon(Icons.fitness_center_outlined),
                selectedIcon: Icon(Icons.fitness_center),
                label: 'WORKOUT',
              ),
              NavigationDestination(
                icon: Icon(Icons.monitor_weight_outlined),
                selectedIcon: Icon(Icons.monitor_weight),
                label: 'PROGRESS',
              ),
            ],
          );
        },
      ),
    );
  }
}
