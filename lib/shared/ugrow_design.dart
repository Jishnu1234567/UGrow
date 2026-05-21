import 'package:flutter/material.dart';

class UGrowColors {
  static const lime = Color(0xFFB6FF00);
  static const cyan = Color(0xFF00E5FF);
  static const ink = Color(0xFF0C0D0C);
  static const black = Color(0xFF050606);
  static const panel = Color(0xFF171817);
  static const panel2 = Color(0xFF232422);
  static const border = Color(0xFF465135);
  static const muted = Color(0xFFD7DDC8);
  static const danger = Color(0xFFFFB4AB);
}

class UGrowText {
  static TextStyle mono(
    BuildContext context, {
    double size = 12,
    Color? color,
    FontWeight weight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: size,
      height: 1.12,
      letterSpacing: 0,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      fontWeight: weight,
    );
  }
}

class UGrowPage extends StatelessWidget {
  const UGrowPage({required this.children, this.padding, super.key});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class UGrowCard extends StatelessWidget {
  const UGrowCard({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.accent = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: accent ? UGrowColors.panel2 : UGrowColors.panel,
        border: Border.all(
          color: accent ? UGrowColors.lime : UGrowColors.border,
          width: accent ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: UGrowColors.lime.withValues(alpha: accent ? 0.12 : 0.04),
            blurRadius: accent ? 24 : 12,
          ),
        ],
      ),
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {this.color = UGrowColors.cyan, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: UGrowText.mono(context, size: 12, color: color),
      ),
    );
  }
}

class NeonButton extends StatelessWidget {
  const NeonButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            label.toUpperCase(),
            overflow: TextOverflow.ellipsis,
            style: UGrowText.mono(
              context,
              size: 12,
              color: outlined ? UGrowColors.lime : Colors.black,
            ),
          ),
        ),
      ],
    );

    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(50)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      side: WidgetStatePropertyAll(
        outlined
            ? const BorderSide(color: UGrowColors.lime, width: 2)
            : BorderSide.none,
      ),
      backgroundColor: WidgetStatePropertyAll(
        outlined ? Colors.transparent : UGrowColors.lime,
      ),
      foregroundColor: WidgetStatePropertyAll(
        outlined ? UGrowColors.lime : Colors.black,
      ),
    );

    return outlined
        ? OutlinedButton(onPressed: onPressed, style: style, child: child)
        : FilledButton(onPressed: onPressed, style: style, child: child);
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    required this.value,
    this.color = UGrowColors.lime,
    this.trackColor = const Color(0xFF3A3B38),
    super.key,
  });

  final double value;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: LinearProgressIndicator(
        minHeight: 4,
        value: value.clamp(0, 1),
        backgroundColor: trackColor,
        color: color,
      ),
    );
  }
}
