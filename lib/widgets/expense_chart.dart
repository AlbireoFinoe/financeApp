import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpenseChart extends StatelessWidget {
  const ExpenseChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                  return Text(days[value.toInt() % days.length]);
                },
              ),
            ),
          ),
          gridData: FlGridData(show: false),
          barGroups: [
            BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 30, color: Colors.teal)]),
            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 22, color: Colors.teal)]),
            BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 27, color: Colors.teal)]),
            BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 35, color: Colors.teal)]),
            BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 20, color: Colors.teal)]),
            BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 15, color: Colors.teal)]),
            BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 18, color: Colors.teal)]),
          ],
        ),
      ),
    );
  }
}
