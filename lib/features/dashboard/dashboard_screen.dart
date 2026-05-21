import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/ugrow_design.dart';
import '../data/app_data_provider.dart';
import 'widgets/calorie_ring.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final totals = data.todaysNutritionTotals;
    final goal = data.dailyCalorieGoal;
    final exercise = data.estimatedActiveBurn;

    return UGrowPage(
      children: [
        UGrowCard(
          accent: true,
          child: Column(
            children: [
              Text(
                'DAILY CALORIE BUDGET',
                textAlign: TextAlign.center,
                style: UGrowText.mono(context, color: UGrowColors.muted),
              ),
              const SizedBox(height: 14),
              CalorieRing(
                progress: data.calorieProgress,
                remainingCalories: data.remainingCalories,
                consumedCalories: totals.calories,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _BudgetItem(label: 'INTAKE', value: '${totals.calories}'),
                  const SizedBox(width: 34),
                  _BudgetItem(
                    label: 'EXERCISE',
                    value: '+$exercise',
                    color: UGrowColors.cyan,
                  ),
                  const Spacer(),
                  Text(
                    'GOAL\n$goal',
                    textAlign: TextAlign.right,
                    style: UGrowText.mono(context, color: UGrowColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        UGrowCard(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  SectionLabel('EST. ACTIVE BURN'),
                  Spacer(),
                  Icon(Icons.bolt, color: UGrowColors.cyan, size: 28),
                ],
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$exercise ',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0,
                          ),
                    ),
                    TextSpan(
                      text: 'KCAL',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Text('Session Intensity'),
                  const Spacer(),
                  Text(
                    exercise > 420 ? 'HIGH' : 'BASE',
                    style: UGrowText.mono(context, color: UGrowColors.lime),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ProgressBar(value: (exercise / 600).clamp(0, 1)),
            ],
          ),
        ),
        const _HeartRateCard(),
        _MacroPanel(
          label: 'CARBS',
          grams: totals.carbs,
          target: 250,
          color: UGrowColors.cyan,
          icon: Icons.bubble_chart,
        ),
        _MacroPanel(
          label: 'PROTEIN',
          grams: totals.protein,
          target: 150,
          color: UGrowColors.lime,
          icon: Icons.fitness_center,
        ),
        _MacroPanel(
          label: 'FATS',
          grams: totals.fats,
          target: 70,
          color: const Color(0xFFFFB4AB),
          icon: Icons.water_drop,
        ),
        NeonButton(
          label: '+   LOG MEAL',
          onPressed: () {},
        ),
        const SizedBox(height: 12),
        NeonButton(
          label: 'VIEW HISTORY',
          icon: Icons.history,
          outlined: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _BudgetItem extends StatelessWidget {
  const _BudgetItem({
    required this.label,
    required this.value,
    this.color = Colors.white,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: UGrowText.mono(context, color: UGrowColors.muted)),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
        ),
      ],
    );
  }
}

class _HeartRateCard extends StatelessWidget {
  const _HeartRateCard();

  @override
  Widget build(BuildContext context) {
    return UGrowCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF3A1517),
              border: Border.all(color: const Color(0xFFFFB4AB)),
            ),
            child: const Icon(Icons.favorite_border, color: Color(0xFFFFB4AB)),
          ),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AVG HEART RATE',
                style: UGrowText.mono(context, color: UGrowColors.muted),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '68 ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    TextSpan(
                      text: 'BPM',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroPanel extends StatelessWidget {
  const _MacroPanel({
    required this.label,
    required this.grams,
    required this.target,
    required this.color,
    required this.icon,
  });

  final String label;
  final double grams;
  final double target;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : (grams / target).clamp(0.0, 1.0);
    return UGrowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: UGrowText.mono(context, color: UGrowColors.muted),
              ),
              const Spacer(),
              Icon(icon, color: Colors.white.withValues(alpha: 0.12), size: 52),
            ],
          ),
          Text(
            '${grams.round()}g',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          ProgressBar(value: ratio, color: color),
          const SizedBox(height: 8),
          Text('${(ratio * 100).round()}% OF GOAL'),
        ],
      ),
    );
  }
}
