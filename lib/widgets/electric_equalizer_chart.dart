import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';

import 'dart:async';
import 'dart:math';

class ElectricEqualizerChart extends StatefulWidget {
  const ElectricEqualizerChart({super.key});

  @override
  State<ElectricEqualizerChart> createState() => _ElectricEqualizerChartState();
}

class _ElectricEqualizerChartState extends State<ElectricEqualizerChart> {
  late Timer _timer;
  double t = 0;

  final int barCount = 20;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      setState(() {
        t += 0.15;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  double getValue(int i) {
    double base = sin(t + i * 0.4) * 4 + sin(t * 1.5 + i * 0.2) * 2 + 10;

    // center energy boost (like power spike)
    double centerBoost = exp(-pow((i - barCount / 2) / 6, 2)) * 5;

    return (base + centerBoost).clamp(4, 18);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 20,
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(barCount, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: getValue(i),
                  width: 6,
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    colors: [
                      Colors.tealAccent,
                      Colors.greenAccent,
                      Colors.yellowAccent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ],
            );
          }),
        ),
        swapAnimationDuration: const Duration(milliseconds: 80),
        swapAnimationCurve: Curves.linear,
      ),
    );
  }
}
