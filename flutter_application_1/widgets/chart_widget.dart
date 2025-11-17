import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BullyingChart extends StatelessWidget {
  final Map<String, dynamic> detail;

  const BullyingChart({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final data = detail.entries.map((e) {
      final value = e.value["skor"] as num;
      return BarChartGroupData(
        x: detail.keys.toList().indexOf(e.key),
        barRods: [
          BarChartRodData(
            toY: value.toDouble(),
            color: Colors.deepPurpleAccent,
            width: 18,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    }).toList();

    return AspectRatio(
      aspectRatio: 1.4,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 32),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 46,
                getTitlesWidget: (double value, TitleMeta meta) {
                  final index = value.toInt();
                  final keys = detail.keys.toList();
                  if (index < 0 || index >= keys.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      keys[index],
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: data,
          maxY: 100,
        ),
      ),
    );
  }
}
