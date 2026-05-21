import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../shared/ugrow_design.dart';
import '../data/app_data_provider.dart';
import 'widgets/weight_line_chart.dart';

class WeightGuestScreen extends StatefulWidget {
  const WeightGuestScreen({super.key});

  @override
  State<WeightGuestScreen> createState() => _WeightGuestScreenState();
}

class _WeightGuestScreenState extends State<WeightGuestScreen> {
  final _weightController = TextEditingController();
  bool _showSyncPanel = true;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final entries = data.weightEntries;
    final firstWeight = entries.isEmpty ? 82.0 : entries.first.weightKg;
    final latestWeight = entries.isEmpty ? 79.0 : entries.last.weightKg;
    final loss = firstWeight - latestWeight;

    return UGrowPage(
      children: [
        Text(
          'PROGRESS ENGINE',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text(
          'DATA_SYNCED: 0.003S AGO',
          style: UGrowText.mono(context, color: UGrowColors.muted),
        ),
        const SizedBox(height: 20),
        UGrowCard(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('WEIGHT_TREND_30D'),
                      Text(
                        '${firstWeight.toStringAsFixed(0)}kg -> ${latestWeight.toStringAsFixed(0)}kg',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${loss >= 0 ? '-' : '+'}${loss.abs().toStringAsFixed(1)}kg',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: UGrowColors.lime,
                            ),
                      ),
                      Text(
                        'TOTAL_LOSS',
                        style: UGrowText.mono(
                          context,
                          color: UGrowColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              WeightLineChart(entries: entries),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('DAY 1', style: UGrowText.mono(context)),
                  Text('DAY 15', style: UGrowText.mono(context)),
                  Text('TODAY', style: UGrowText.mono(context)),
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
              const SectionLabel('GUEST_MODE_ACTIVE'),
              Text(
                'Elite Athlete',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Data is currently stored locally. Synchronize with UGrow cloud for advanced analytics.',
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: !data.isGuestMode,
                onChanged: (value) => data.setGuestMode(!value),
                title: Text(
                  'ENABLE_CLOUD_SYNC',
                  style: UGrowText.mono(context, color: Colors.white),
                ),
              ),
              NeonButton(
                label: 'UPGRADE_TO_PRO',
                onPressed: () => setState(() => _showSyncPanel = true),
              ),
            ],
          ),
        ),
        UGrowCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Text(
                      'WEIGHT_HISTORY_LOG',
                      style: UGrowText.mono(context, color: Colors.white),
                    ),
                    const Spacer(),
                    const Icon(Icons.history, size: 18),
                  ],
                ),
              ),
              const Divider(height: 1, color: UGrowColors.border),
              if (entries.isEmpty)
                const _HistoryRow(
                  date: '24 OCT\n06:42 AM',
                  weight: '79.0',
                  milestone: true,
                )
              else
                for (final entry in entries.reversed.take(4))
                  _HistoryRow(
                    date: DateFormat('dd MMM\nhh:mm a').format(entry.loggedAt),
                    weight: entry.weightKg.toStringAsFixed(1),
                    milestone: entry == entries.last,
                  ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: Text(
                    'VIEW_ALL_RECORDS',
                    style: UGrowText.mono(context, color: UGrowColors.lime),
                  ),
                ),
              ),
            ],
          ),
        ),
        UGrowCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('LOG_WEIGHT'),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Weight kg'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 74,
                    height: 56,
                    child: NeonButton(
                      label: '+',
                      onPressed: () => _addWeight(data),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_showSyncPanel)
          _SyncPanel(onClose: () => setState(() => _showSyncPanel = false)),
      ],
    );
  }

  Future<void> _addWeight(AppDataProvider data) async {
    final weight = double.tryParse(_weightController.text);
    if (weight == null) {
      return;
    }
    await data.addWeightEntry(data.createWeightEntry(weight));
    _weightController.clear();
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.date,
    required this.weight,
    this.milestone = false,
  });

  final String date;
  final String weight;
  final bool milestone;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox(
                width: 62,
                child: Text(date, style: UGrowText.mono(context)),
              ),
              Container(width: 1, height: 44, color: UGrowColors.border),
              const SizedBox(width: 22),
              Text(
                weight,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(width: 8),
              Text('KG', style: UGrowText.mono(context)),
              const Spacer(),
              if (milestone)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  color: UGrowColors.lime.withValues(alpha: 0.12),
                  child: Text(
                    'MILESTONE_REACHED',
                    style: UGrowText.mono(
                      context,
                      size: 9,
                      color: UGrowColors.lime,
                    ),
                  ),
                ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const Divider(height: 1, color: UGrowColors.border),
      ],
    );
  }
}

class _SyncPanel extends StatelessWidget {
  const _SyncPanel({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: UGrowColors.panel2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            color: UGrowColors.border,
            margin: const EdgeInsets.only(bottom: 28),
          ),
          const Icon(
            Icons.cloud_upload_outlined,
            color: UGrowColors.lime,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            'SYNC YOUR PROGRESS',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Sign in to unlock cloud backup, cross-device sync, and advanced athletic analytics.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 26),
          NeonButton(
            label: 'CONTINUE_WITH_GOOGLE',
            onPressed: onClose,
            outlined: true,
          ),
          const SizedBox(height: 14),
          NeonButton(label: 'SIGN_IN_WITH_UGROW_ID', onPressed: onClose),
          const SizedBox(height: 18),
          TextButton(
            onPressed: onClose,
            child: Text(
              'CONTINUE_AS_GUEST',
              style: UGrowText.mono(context, color: UGrowColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
