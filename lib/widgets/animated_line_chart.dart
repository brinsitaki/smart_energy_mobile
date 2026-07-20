import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';

class AnimatedLineChart extends StatelessWidget {
  final List<FlSpot> spots;
  final double maxY;
  final Color color;

  const AnimatedLineChart({
    super.key,
    required this.spots,
    this.maxY = 5,
    this.color = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 900),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final animatedSpots =
            spots.map((s) => FlSpot(s.x, s.y * value)).toList();

        return LineChart(
          LineChartData(
            minY: 0,
            maxY: maxY,
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: animatedSpots,
                isCurved: true,
                color: color,
                barWidth: 3,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: color.withOpacity(0.2 * value),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
