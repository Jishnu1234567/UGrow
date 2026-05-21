import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/models/food_log.dart';
import '../../shared/ugrow_design.dart';
import '../data/app_data_provider.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final _mealPromptController = TextEditingController();
  String _scannerState = 'SCANNER_IDLE';
  String _suggestion = 'Enter a food goal to generate local suggestions.';

  static const _mockItems = [
    {
      'label': 'PROTEIN_BAR',
      'mode': FoodLogSource.barcodeSimulator,
      'json': {
        'name': 'Alpha Protein Bar',
        'calories': 240,
        'carbs': 22,
        'protein': 21,
        'fats': 8,
      },
    },
    {
      'label': 'OATMEAL_PACK',
      'mode': FoodLogSource.labelSimulator,
      'json': {
        'name': 'Cinnamon Oatmeal Pack',
        'calories': 180,
        'carbs': 31,
        'protein': 6,
        'fats': 4,
      },
    },
    {
      'label': 'MEAL_BOWL',
      'mode': FoodLogSource.labelSimulator,
      'json': {
        'name': 'Chicken Rice Meal Bowl',
        'calories': 520,
        'carbs': 58,
        'protein': 36,
        'fats': 15,
      },
    },
  ];

  @override
  void dispose() {
    _mealPromptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final logs = data.todaysFoodLogs;

    return UGrowPage(
      children: [
        Text(
          'NUTRITION LOG',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: UGrowColors.lime,
              ),
        ),
        const SizedBox(height: 6),
        const Text('Simulated scanner pipeline for web alpha testing.'),
        const SizedBox(height: 18),
        UGrowCard(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('IMMERSIVE SCANNER'),
              Container(
                height: 210,
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: UGrowColors.border),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Icon(
                        Icons.document_scanner_outlined,
                        size: 80,
                        color: UGrowColors.cyan,
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(painter: _ScannerPainter()),
                    ),
                    Positioned(
                      left: 14,
                      bottom: 14,
                      child: Text(
                        _scannerState,
                        style: UGrowText.mono(
                          context,
                          color: UGrowColors.cyan,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final item in _mockItems)
                    OutlinedButton.icon(
                      onPressed: () => _scanMockItem(data, item),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(item['label']! as String),
                    ),
                ],
              ),
            ],
          ),
        ),
        UGrowCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('AI MEAL SUGGESTION'),
              TextField(
                controller: _mealPromptController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'high-protein vegetarian dinner',
                ),
              ),
              const SizedBox(height: 14),
              NeonButton(
                label: 'GENERATE_SUGGESTION',
                icon: Icons.auto_awesome,
                onPressed: () => _generateSuggestion(data),
              ),
              const SizedBox(height: 14),
              Text(_suggestion),
            ],
          ),
        ),
        const SectionLabel('TODAYS_LOG'),
        if (logs.isEmpty)
          const UGrowCard(child: Text('NO_FOOD_LOGGED_YET'))
        else
          for (final log in logs)
            UGrowCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.restaurant, color: UGrowColors.lime),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${log.calories} KCAL | C ${log.carbs}G | '
                          'P ${log.protein}G | F ${log.fats}G',
                          style: UGrowText.mono(
                            context,
                            color: UGrowColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete log',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => data.deleteFoodLog(log.id),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Future<void> _scanMockItem(
    AppDataProvider data,
    Map<String, Object> item,
  ) async {
    setState(() => _scannerState = 'DECODING_${item['label']}');
    await Future<void>.delayed(const Duration(milliseconds: 240));
    final log = data.foodLogFromMockJson(
      item['json']! as Map<String, dynamic>,
      source: item['mode']! as FoodLogSource,
    );
    await data.addFoodLog(log);
    setState(() => _scannerState = 'PARSED_${log.calories}_KCAL');
  }

  void _generateSuggestion(AppDataProvider data) {
    final prompt = _mealPromptController.text.trim();
    final remaining = data.remainingCalories;
    final proteinTarget = remaining > 650 ? '35-45g protein' : '20-30g protein';
    setState(() {
      _suggestion = prompt.isEmpty
          ? 'Target $remaining kcal with $proteinTarget, slow carbs, and one clear fat source.'
          : 'For "$prompt": build around $remaining kcal, $proteinTarget, and 8-12g fiber.';
    });
  }
}

class _ScannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = UGrowColors.lime.withValues(alpha: 0.42)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final rect = Rect.fromLTWH(26, 26, size.width - 52, size.height - 52);
    canvas.drawRect(rect, paint);

    final linePaint = Paint()
      ..color = UGrowColors.cyan
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(34, size.height * 0.56),
      Offset(size.width - 34, size.height * 0.56),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
