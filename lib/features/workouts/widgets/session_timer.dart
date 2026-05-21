import 'dart:async';

import 'package:flutter/material.dart';

class SessionTimer extends StatefulWidget {
  const SessionTimer({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<SessionTimer> createState() => _SessionTimerState();
}

class _SessionTimerState extends State<SessionTimer> {
  Timer? _timer;
  int _seconds = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');

    return Row(
      children: [
        Text(
          '$minutes:$seconds',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(
          tooltip: _running ? 'Pause timer' : 'Start timer',
          onPressed: _toggle,
          icon: Icon(_running ? Icons.pause : Icons.play_arrow),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: 'Reset timer',
          onPressed: _reset,
          icon: const Icon(Icons.restart_alt),
        ),
        const Spacer(),
        FilledButton.icon(
          onPressed: widget.onComplete,
          icon: const Icon(Icons.check),
          label: const Text('Log Session'),
        ),
      ],
    );
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
    setState(() => _running = true);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _seconds = 0;
    });
  }
}
