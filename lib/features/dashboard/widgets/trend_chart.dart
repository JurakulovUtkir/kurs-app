import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/analytics.dart';

class TrendChartWidget extends StatelessWidget {
  final TrendChart chart;
  const TrendChartWidget({super.key, required this.chart});

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    final int v;
    if (cleaned.length == 6) {
      v = int.parse('FF$cleaned', radix: 16);
    } else if (cleaned.length == 8) {
      v = int.parse(cleaned, radix: 16);
    } else {
      return AppColors.primary;
    }
    return Color(v);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (chart.points.isEmpty || chart.series.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text('Ma\'lumot yo\'q', style: TextStyle(color: cs.onSurfaceVariant)),
      );
    }

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          gridData: FlGridData(
            show: true,
            horizontalInterval: 25,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: cs.outline.withValues(alpha: 0.2),
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 25,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= chart.points.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      chart.points[idx].period,
                      style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => cs.inverseSurface,
              getTooltipItems: (spots) => spots.map((s) {
                return LineTooltipItem(
                  '${s.y.toStringAsFixed(0)}%',
                  TextStyle(
                    color: cs.onInverseSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: chart.series.map((series) {
            final color = _parseColor(series.color);
            final spots = <FlSpot>[];
            for (var i = 0; i < chart.points.length; i++) {
              final v = chart.points[i].values[series.key] ?? 0;
              spots.add(FlSpot(i.toDouble(), v.toDouble()));
            }
            return LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: color,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                  radius: 4,
                  color: color,
                  strokeWidth: 2,
                  strokeColor: Theme.of(context).cardTheme.color ?? Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0.25),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class TrendLegend extends StatelessWidget {
  final TrendChart chart;
  const TrendLegend({super.key, required this.chart});

  Color _parseColor(String hex) {
    final c = hex.replaceFirst('#', '');
    if (c.length == 6) return Color(int.parse('FF$c', radix: 16));
    if (c.length == 8) return Color(int.parse(c, radix: 16));
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    if (chart.series.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: chart.series.map((s) {
        final color = _parseColor(s.color);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              s.label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
