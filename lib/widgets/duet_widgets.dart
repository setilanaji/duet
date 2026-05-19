import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../theme/tokens.dart';

class DuetCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final List<BoxShadow>? shadow;
  final BoxBorder? border;

  const DuetCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(22),
    this.radius = DuetTokens.radiusLg,
    this.shadow,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ?? DuetTokens.cardShadow,
        border: border,
      ),
      child: child,
    );
  }
}

class DuetSoftCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  const DuetSoftCard({super.key, required this.child, this.color, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? DuetTokens.cMist,
        borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
      ),
      child: child,
    );
  }
}

class DuetPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const DuetPill({super.key, required this.label, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? primary.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? primary : DuetTokens.cBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? primary : DuetTokens.cSubtle,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class DuetPillRow extends StatelessWidget {
  final List<Widget> children;
  const DuetPillRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Wrap(spacing: 10, runSpacing: 10, children: children);
}

class MiniLabel extends StatelessWidget {
  final String text;
  const MiniLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: DuetTokens.cSubtle,
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class DuetProgress extends StatelessWidget {
  final double value; // 0..1
  final Color? color;
  final Color background;
  final double height;
  const DuetProgress({
    super.key,
    required this.value,
    this.color,
    this.background = const Color(0xFFECEFF0),
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Stack(children: [
        Container(height: height, color: background),
        FractionallySizedBox(
          widthFactor: clamped,
          child: Container(
            height: height,
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ]),
    );
  }
}

class CircleAvatarBadge extends StatelessWidget {
  final String initials;
  final double size;
  final Color? background;
  const CircleAvatarBadge({super.key, required this.initials, this.size = 42, this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? Theme.of(context).colorScheme.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: size * 0.36),
      ),
    );
  }
}

class CategoryIcon extends StatelessWidget {
  final Category? category;
  final double size;
  const CategoryIcon({super.key, required this.category, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final color = category == null ? DuetTokens.cBlush : DuetTokens.fromHex(category!.color);
    final letter = category?.name.isNotEmpty == true ? category!.name[0].toUpperCase() : '·';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: size * 0.42),
      ),
    );
  }
}

class Mascot extends StatelessWidget {
  final MascotPose pose;
  final double size;
  const Mascot({super.key, this.pose = MascotPose.wave, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final asset = switch (pose) {
      MascotPose.wave => 'assets/mascots/duet-wave.png',
      MascotPose.heart => 'assets/mascots/duet-heart.png',
      MascotPose.cheer => 'assets/mascots/duet-cheer.png',
      MascotPose.calm => 'assets/mascots/duet-calm.png',
    };
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }
}

class NamedMascot extends StatelessWidget {
  final String name;
  final double size;
  const NamedMascot({super.key, required this.name, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset('assets/mascots/duet-$name.png', fit: BoxFit.contain),
    );
  }
}

/// Single-series bar chart. Bars are vertical columns with rounded tops.
class DuetBarChart extends StatelessWidget {
  final List<double> bars; // 0..1
  final double height;
  final List<String>? labels;
  const DuetBarChart({super.key, required this.bars, this.height = 110, this.labels});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: labels == null ? height : height + 22,
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < bars.length; i++) ...[
                  Expanded(
                    child: _Bar(
                      value: bars[i],
                      maxHeight: height,
                      color: i.isOdd ? DuetTokens.cMint : primary,
                    ),
                  ),
                  if (i != bars.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ),
          if (labels != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < labels!.length; i++) ...[
                  Expanded(
                    child: Center(
                      child: Text(
                        labels![i],
                        style: const TextStyle(
                          fontSize: 11,
                          color: DuetTokens.cSubtle,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (i != labels!.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Grouped bar chart used on dashboards (paired income vs spending columns).
class DuetGroupedBarChart extends StatelessWidget {
  final List<({double primary, double secondary})> groups;
  final List<String>? labels;
  final double height;
  final Color? primaryColor;
  final Color? secondaryColor;

  const DuetGroupedBarChart({
    super.key,
    required this.groups,
    this.labels,
    this.height = 130,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = primaryColor ?? Theme.of(context).colorScheme.primary;
    final s = secondaryColor ?? DuetTokens.cLime;
    return SizedBox(
      height: labels == null ? height : height + 22,
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < groups.length; i++) ...[
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: _Bar(value: groups[i].primary, maxHeight: height, color: p)),
                        const SizedBox(width: 4),
                        Expanded(child: _Bar(value: groups[i].secondary, maxHeight: height, color: s)),
                      ],
                    ),
                  ),
                  if (i != groups.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ),
          if (labels != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < labels!.length; i++) ...[
                  Expanded(
                    child: Center(
                      child: Text(
                        labels![i],
                        style: const TextStyle(
                          fontSize: 11,
                          color: DuetTokens.cSubtle,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (i != labels!.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double value;
  final double maxHeight;
  final Color color;
  const _Bar({required this.value, required this.maxHeight, required this.color});

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final h = (maxHeight * clamped).clamp(4.0, maxHeight);
    return Container(
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
    );
  }
}

class DuetDonut extends StatelessWidget {
  final List<({Color color, double value})> slices;
  final double size;
  final Widget? center;
  const DuetDonut({super.key, required this.slices, this.size = 160, this.center});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _DonutPainter(slices),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: center),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<({Color color, double value})> slices;
  _DonutPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) {
      final paint = Paint()
        ..color = DuetTokens.cMist
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24;
      canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2 - 14, paint);
      return;
    }
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - 14);
    double start = -1.5708;
    for (final slice in slices) {
      final sweep = (slice.value / total) * 6.2832;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep - 0.04, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailingText;
  final Widget? trailing;
  const SectionHeader({super.key, required this.title, this.trailingText, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(title, style: theme.titleLarge?.copyWith(fontSize: 18)),
        ),
        if (trailingText != null) DuetPill(label: trailingText!),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class StatBlock extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;
  const StatBlock({super.key, required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    return DuetSoftCard(
      color: accent?.withValues(alpha: 0.16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MiniLabel(label),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: DuetTokens.cCharcoal)),
        ],
      ),
    );
  }
}

/// Horizontal blush card with a mascot on the left and a speech message on
/// the right. Optional accent corner icon (a small sparkle).
class DuetMascotCard extends StatelessWidget {
  final String mascotAsset; // e.g. 'wave', 'heart', 'helper'
  final String greeting;
  final String message;
  final Widget? accent;
  final Color background;
  const DuetMascotCard({
    super.key,
    this.mascotAsset = 'wave',
    required this.greeting,
    required this.message,
    this.accent,
    this.background = DuetTokens.cBlush,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 18, 18),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(DuetTokens.radiusLg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              NamedMascot(name: mascotAsset, size: 88),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greeting,
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        color: DuetTokens.cSubtle,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (accent != null)
          Positioned(top: 10, right: 14, child: accent!),
      ],
    );
  }
}

/// Row-style toggle: leading icon container, title + subtitle, trailing switch.
class DuetToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? iconColor;
  const DuetToggleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final primary = iconColor ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DuetTokens.radiusLg),
        border: Border.all(color: DuetTokens.cBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12, height: 1.3)),
                ],
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged, activeThumbColor: primary),
        ],
      ),
    );
  }
}

/// Onboarding step indicator. Active dot is wider and tinted primary.
class DuetPaginationDots extends StatelessWidget {
  final int count;
  final int activeIndex;
  const DuetPaginationDots({super.key, required this.count, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == activeIndex ? 24 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: i == activeIndex ? primary : DuetTokens.cBorder,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ],
    );
  }
}

/// Form field with label on top, large value below, on a mist surface,
/// optional trailing icon. Wraps a TextField for editing.
class DuetField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const DuetField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.trailingIcon,
    this.onTrailingTap,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      decoration: BoxDecoration(
        color: DuetTokens.cMist,
        borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: DuetTokens.cSubtle,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  readOnly: readOnly,
                  onTap: onTap,
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: hintText,
                    filled: false,
                  ),
                  style: const TextStyle(
                    color: DuetTokens.cCharcoal,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          if (trailingIcon != null)
            IconButton(
              onPressed: onTrailingTap,
              icon: Icon(trailingIcon, color: DuetTokens.cSubtle),
              splashRadius: 22,
            ),
        ],
      ),
    );
  }
}

/// Big two-tone screen title — second word/phrase in primary.
class TwoToneTitle extends StatelessWidget {
  final String first;
  final String accent;
  const TwoToneTitle({super.key, required this.first, required this.accent});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final style = Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32, height: 1.1);
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '$first '),
          TextSpan(text: accent, style: TextStyle(color: primary)),
        ],
      ),
    );
  }
}

// ============================================================================
// Chart + visualization widgets (Image 3/4/5 references)
// ============================================================================

/// Smooth area-line chart. Wraps fl_chart with Duet defaults: pink line, soft
/// gradient fill, rounded dots, optional baseline grid.
class DuetLineChart extends StatelessWidget {
  final List<double> values;
  final List<String>? labels;
  final double height;
  final Color? color;
  final bool showArea;
  final bool showDots;
  final bool showBaseline;

  const DuetLineChart({
    super.key,
    required this.values,
    this.labels,
    this.height = 200,
    this.color,
    this.showArea = true,
    this.showDots = true,
    this.showBaseline = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    final maxV = values.isEmpty ? 1.0 : values.reduce(math.max);
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxV * 1.15,
          gridData: FlGridData(
            show: showBaseline,
            drawVerticalLine: false,
            horizontalInterval: maxV / 4,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: DuetTokens.cBorder, strokeWidth: 1, dashArray: [4, 6]),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: labels != null,
                reservedSize: 22,
                interval: 1,
                getTitlesWidget: (value, _) {
                  final i = value.toInt();
                  if (labels == null || i < 0 || i >= labels!.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      labels![i],
                      style: const TextStyle(
                        color: DuetTokens.cSubtle,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => DuetTokens.cCharcoal,
              tooltipRoundedRadius: 10,
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              getTooltipItems: (touched) => [
                for (final t in touched)
                  LineTooltipItem(
                    t.y.toStringAsFixed(0),
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.32,
              color: c,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: showDots,
                getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 2.4,
                  strokeColor: c,
                ),
              ),
              belowBarData: BarAreaData(
                show: showArea,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.withValues(alpha: 0.28), c.withValues(alpha: 0.02)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Heatmap calendar grid. [values] is one entry per day (intensity 0..1).
/// Renders weeks as columns (Mon-Sun rows).
class DuetHeatmapCalendar extends StatelessWidget {
  final List<double> values; // length should be 7*N for clean columns
  final Color? color;
  final double cellSize;
  final double gap;

  const DuetHeatmapCalendar({
    super.key,
    required this.values,
    this.color,
    this.cellSize = 18,
    this.gap = 5,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    final weeks = (values.length / 7).ceil();
    return SizedBox(
      height: 7 * cellSize + 6 * gap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var w = 0; w < weeks; w++) ...[
            Column(
              children: [
                for (var d = 0; d < 7; d++) ...[
                  Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      color: _cellColor(c, _idx(w, d)),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  if (d != 6) SizedBox(height: gap),
                ],
              ],
            ),
            if (w != weeks - 1) SizedBox(width: gap),
          ],
        ],
      ),
    );
  }

  double _idx(int week, int day) {
    final i = week * 7 + day;
    if (i >= values.length) return 0;
    return values[i].clamp(0.0, 1.0);
  }

  Color _cellColor(Color c, double v) {
    if (v <= 0.001) return DuetTokens.cMist;
    return Color.lerp(c.withValues(alpha: 0.15), c, v.clamp(0.0, 1.0))!;
  }
}

/// Circular progress ring with center label. Stroke is rounded and the
/// untouched track stays subtle.
class DuetRingProgress extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final double stroke;
  final Color? color;
  final Widget? center;

  const DuetRingProgress({
    super.key,
    required this.value,
    this.size = 120,
    this.stroke = 12,
    this.color,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(value: value.clamp(0.0, 1.0), color: c, stroke: stroke),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final double stroke;
  _RingPainter({required this.value, required this.color, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2 - stroke / 2;
    final center = size.center(Offset.zero);
    final track = Paint()
      ..color = DuetTokens.cMist
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);

    final progress = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 2, value * 2 * math.pi, false, progress);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color || old.stroke != stroke;
}

/// Compact KPI card: small label, big value, optional sub-label/trend chip.
class DuetKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final IconData? icon;
  final Color? accent;

  const DuetKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = accent ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DuetTokens.radiusLg),
        boxShadow: DuetTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: a.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: a, size: 18),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(child: MiniLabel(label)),
            ],
          ),
          const SizedBox(height: 10),
          Text(value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: DuetTokens.cCharcoal)),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(sub!, style: const TextStyle(color: DuetTokens.cSubtle, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}


// ============================================================================
// Layout: responsive flex grid
// ============================================================================

/// Responsive grid that flows children into rows of N columns based on the
/// available [LayoutBuilder] width. Each row is wrapped in [IntrinsicHeight]
/// so card heights align nicely per row.
///
/// Use this instead of a `Wrap` with fixed-width `SizedBox`es — children
/// then expand to fill the row evenly, regardless of viewport.
class DuetGrid extends StatelessWidget {
  final List<Widget> children;

  /// Columns when the *content area* (not the viewport) is below 600px.
  final int compactColumns;

  /// Columns when the content area is 600..1023px.
  final int mediumColumns;

  /// Columns when the content area is ≥ 1024px.
  final int expandedColumns;

  final double spacing;
  final double runSpacing;

  const DuetGrid({
    super.key,
    required this.children,
    this.compactColumns = 1,
    this.mediumColumns = 2,
    this.expandedColumns = 3,
    this.spacing = 16,
    this.runSpacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w < 600
            ? compactColumns
            : w < 1024
                ? mediumColumns
                : expandedColumns;
        final clamped = cols.clamp(1, children.length);
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += clamped) {
          final rowChildren = <Widget>[];
          for (var j = 0; j < clamped; j++) {
            final idx = i + j;
            if (idx < children.length) {
              rowChildren.add(Expanded(child: children[idx]));
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
            if (j < clamped - 1) rowChildren.add(SizedBox(width: spacing));
          }
          rows.add(IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ));
          if (i + clamped < children.length) rows.add(SizedBox(height: runSpacing));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: rows,
        );
      },
    );
  }
}
