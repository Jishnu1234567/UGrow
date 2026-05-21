import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/models/workout.dart';
import '../../shared/ugrow_design.dart';
import '../data/app_data_provider.dart';
import 'widgets/session_timer.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  String? _activeRoutineId;
  String _aiSuggestion =
      'Based on your plateau in Bench Press, swap Incline DB Press for Floor Press this week to increase lockout strength.';

  static final _templates = [
    WorkoutRoutine(
      id: 'template-push',
      name: 'PUSH DAY - HYPERTROPHY',
      exercises: List.generate(
        8,
        (index) => WorkoutExercise(
          name: 'Push Exercise ${index + 1}',
          sets: 3,
          reps: 10,
          weight: 40,
        ),
      ),
      createdAt: DateTime(2026),
    ),
    WorkoutRoutine(
      id: 'template-legs',
      name: 'LEGS & CORE',
      exercises: List.generate(
        10,
        (index) => WorkoutExercise(
          name: 'Leg Exercise ${index + 1}',
          sets: 4,
          reps: 8,
          weight: 55,
        ),
      ),
      createdAt: DateTime(2026),
    ),
    WorkoutRoutine(
      id: 'template-pull',
      name: 'PULL - EXPLOSIVE',
      exercises: List.generate(
        6,
        (index) => WorkoutExercise(
          name: 'Pull Exercise ${index + 1}',
          sets: 5,
          reps: 5,
          weight: 65,
        ),
      ),
      createdAt: DateTime(2026),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final routines = [..._templates, ...data.workouts];
    final activeRoutine = routines.where((routine) {
      return routine.id == _activeRoutineId;
    }).firstOrNull;

    return UGrowPage(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'WORKOUT BUILDER',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: UGrowColors.lime,
                    ),
              ),
            ),
            IconButton(
              tooltip: 'Workout settings',
              onPressed: () {},
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        const Text(
          'Optimize your output. Build routines that drive hypertrophy.',
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            SectionLabel(
              'ACTIVE ROUTINES [${routines.length.toString().padLeft(2, '0')}]',
            ),
            const Spacer(),
            SizedBox(
              width: 150,
              height: 36,
              child: NeonButton(
                label: '+ NEW ROUTINE',
                onPressed: () => _showNewRoutineDialog(context, data),
              ),
            ),
          ],
        ),
        for (final routine in routines)
          _RoutineCard(
            routine: routine,
            selected: routine.id == _activeRoutineId,
            onStart: () {
              setState(() => _activeRoutineId = routine.id);
              if (!routine.id.startsWith('template-')) {
                data.logWorkoutSession(routine.id);
              }
            },
          ),
        _AddRoutineTile(onTap: () => _showNewRoutineDialog(context, data)),
        const SectionLabel('AI WORKOUT MODIFICATION'),
        UGrowCard(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology_alt, color: UGrowColors.lime),
                  const SizedBox(width: 10),
                  Text(
                    'PERFORMANCE SUGGESTION',
                    style: UGrowText.mono(context, color: UGrowColors.lime),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.bolt,
                    size: 56,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(_aiSuggestion),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: UGrowColors.border),
                ),
                child: Row(
                  children: [
                    Text(
                      'TARGET METRIC',
                      style: UGrowText.mono(context, color: UGrowColors.muted),
                    ),
                    const Spacer(),
                    Text(
                      'LOCKOUT POWER',
                      style: UGrowText.mono(context, color: UGrowColors.lime),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              NeonButton(
                label: 'APPLY MODIFICATION',
                icon: Icons.auto_awesome,
                outlined: true,
                onPressed: () {
                  setState(() {
                    _aiSuggestion =
                        'Applied: next push session now prioritizes floor press, pause reps, and 2 min rest blocks.';
                  });
                },
              ),
            ],
          ),
        ),
        UGrowCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST SESSION',
                      style: UGrowText.mono(context, color: UGrowColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeRoutine?.name ?? 'UPPER A',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '14.2K LBS',
                    style: TextStyle(
                      color: UGrowColors.cyan,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'TOTAL VOLUME',
                    style: UGrowText.mono(context, color: UGrowColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (activeRoutine != null)
          UGrowCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('LIVE SESSION TIMER'),
                Text(activeRoutine.name),
                const SizedBox(height: 12),
                SessionTimer(
                  onComplete: () {
                    if (!activeRoutine.id.startsWith('template-')) {
                      data.logWorkoutSession(activeRoutine.id);
                    }
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showNewRoutineDialog(
    BuildContext context,
    AppDataProvider data,
  ) async {
    final nameController = TextEditingController(text: 'CUSTOM POWER DAY');
    final exerciseController = TextEditingController(text: 'Bench Press');

    final routine = await showDialog<WorkoutRoutine>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('NEW ROUTINE'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Routine name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: exerciseController,
                decoration: const InputDecoration(labelText: 'First exercise'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  data.createRoutine(
                    name: nameController.text.trim(),
                    exercises: [
                      WorkoutExercise(
                        name: exerciseController.text.trim(),
                        sets: 4,
                        reps: 8,
                        weight: 50,
                      ),
                    ],
                  ),
                );
              },
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    exerciseController.dispose();

    if (routine != null && routine.name.isNotEmpty) {
      await data.saveWorkout(routine);
      setState(() => _activeRoutineId = routine.id);
    }
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.selected,
    required this.onStart,
  });

  final WorkoutRoutine routine;
  final bool selected;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final estimatedMinutes = (routine.exercises.length * 7.5).round();
    return UGrowCard(
      accent: selected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routine.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Icon(Icons.more_vert),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _RoutineMetric(
                label: 'EXERCISES',
                value: routine.exercises.length.toString().padLeft(2, '0'),
              ),
              const SizedBox(width: 26),
              _RoutineMetric(
                label: 'EST. TIME',
                value: '$estimatedMinutes MIN',
              ),
            ],
          ),
          const SizedBox(height: 26),
          NeonButton(
            label: 'START SESSION',
            icon: Icons.play_arrow,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _RoutineMetric extends StatelessWidget {
  const _RoutineMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: UGrowText.mono(context, color: UGrowColors.muted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: UGrowColors.lime,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _AddRoutineTile extends StatelessWidget {
  const _AddRoutineTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 132,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          border: Border.all(
            color: UGrowColors.border,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_circle_outline,
                color: UGrowColors.muted.withValues(alpha: 0.55),
                size: 46,
              ),
              const SizedBox(height: 12),
              Text(
                'ADD NEW ROUTINE',
                style: UGrowText.mono(
                  context,
                  color: UGrowColors.muted.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
