import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class WeeklyBarChart extends StatelessWidget {
  // FIX: Changed to List<double> to match Controller State
  final List<double> values;

  const WeeklyBarChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7, // Ensures chart looks good on all screens
      child: BarChart(
        BarChartData(
          maxY: 100,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              // tooltipBgColor: Colors.blueGrey, // Removed deprecated property
              getTooltipColor: (_) => Colors.blueGrey, // Use this instead
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.round()}%',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  // Safety check to prevent index errors
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        days[value.toInt()],
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          barGroups: List.generate(
            values.length,
                (i) => BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i],
                  width: 16, // Slightly wider for modern look
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  // BEAUTIFUL GRADIENT (Teal 700 -> Teal 300)
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F766E), // Teal 700
                      Color(0xFF5EEAD4), // Teal 300
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  // Background bar (gray) to show "empty" space
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100, // Always full height
                    color: Colors.grey.shade100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}