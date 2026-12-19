import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'models.dart';
import 'tokens.dart';
import 'theme.dart';

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.md),
    this.tint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint ?? scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withOpacity(Elev.card),
            blurRadius: Elev.blur,
            offset: Elev.offset,
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return body;
    return InkWell(
      borderRadius: BorderRadius.circular(R.md),
      onTap: onTap,
      child: body,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionTitle(this.title, {super.key, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.sm, top: Sp.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class ScoreRing extends StatelessWidget {
  final int score; // 0..100
  final double size;
  final String? caption;
  final L? l;

  const ScoreRing(this.score, {super.key, this.size = 64, this.caption, this.l});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = attentionColor(score);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: size * 0.11,
              backgroundColor: scheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text((l ?? L.bnL).n(score),
                  style: TextStyle(
                      fontSize: size * 0.3,
                      fontWeight: FontWeight.w700,
                      color: color)),
              if (caption != null)
                Text(caption!,
                    style: TextStyle(
                        fontSize: size * 0.13,
                        color: scheme.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The attention score when there is one, and a plain "no number yet" ring when
/// the child has no rating and no topic. A score drawn from nothing is a claim.
class ScoreOrNoData extends StatelessWidget {
  final Student student;
  final double size;
  final String? caption;
  final L? l;

  const ScoreOrNoData(this.student, {super.key, this.size = 64, this.caption, this.l});

  @override
  Widget build(BuildContext context) {
    if (student.hasScoreEvidence) {
      return ScoreRing(student.attention, size: size, caption: caption, l: l);
    }
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outlineVariant, width: 2),
        ),
        child: Center(
          child: Icon(Icons.more_horiz_rounded,
              size: size * 0.42, color: scheme.outline),
        ),
      ),
    );
  }
}

class MeterBar extends StatelessWidget {
  final double value; // 0..1
  final Color? color;
  final double height;

  const MeterBar(this.value, {super.key, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        backgroundColor: scheme.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? scheme.primary),
      ),
    );
  }
}

class Sparkline extends StatelessWidget {
  final List<double> values; // 1..5
  final double height;

  /// A date under each end, so three dots cannot read as three days or three
  /// months. Only drawn when both ends are known.
  final String? startLabel;
  final String? endLabel;

  const Sparkline(this.values,
      {super.key, this.height = 46, this.startLabel, this.endLabel});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final line = SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparkPainter(
          values: values,
          line: scheme.primary,
          fill: scheme.primary.withOpacity(0.16),
          grid: scheme.outlineVariant.withOpacity(0.4),
        ),
      ),
    );
    if (startLabel == null || endLabel == null) return line;
    final style = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line,
        const SizedBox(height: 4),
        Row(
          children: [
            Text(startLabel!, style: style),
            const Spacer(),
            Text(endLabel!, style: style),
          ],
        ),
      ],
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> values;
  final Color line;
  final Color fill;
  final Color grid;

  _SparkPainter({
    required this.values,
    required this.line,
    required this.fill,
    required this.grid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (values.isEmpty) return;
    final n = values.length;
    double dx = n == 1 ? size.width / 2 : size.width / (n - 1);
    final points = <Offset>[];
    for (var i = 0; i < n; i++) {
      final v = values[i].clamp(1.0, 5.0);
      final y = size.height - ((v - 1) / 4) * (size.height - 6) - 3;
      points.add(Offset(n == 1 ? size.width / 2 : i * dx, y));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final midX = (prev.dx + cur.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }
    final area = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    for (final p in points) {
      canvas.drawCircle(p, 3.2, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) =>
      old.values != values || old.line != line;
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const Pill(this.text, {super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(R.pill),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? accent;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accent ?? scheme.primary;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 10),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.insights_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SoftCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 34, color: scheme.primary),
          const SizedBox(height: 14),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(message,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

String ratingWord(L l, int v) {
  switch (v) {
    case 1:
      return l.t('খুব দুর্বল', 'Very weak');
    case 2:
      return l.t('দুর্বল', 'Weak');
    case 3:
      return l.t('মাঝারি', 'Average');
    case 4:
      return l.t('ভালো', 'Good');
    default:
      return l.t('খুব ভালো', 'Very good');
  }
}

Color ratingColor(int v) {
  if (v <= 2) return const Color(0xFFD04B4B);
  if (v == 3) return const Color(0xFFCE8A15);
  return const Color(0xFF2E9168);
}

double clamp01(double v) => math.min(1, math.max(0, v));

/// A short, staggered fade-and-rise used for lists and cards so a screen
/// settles into place instead of snapping.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration duration;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: (widget.index.clamp(0, 8)) * 55);
    Future.delayed(delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, (1 - curved.value) * 14),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
