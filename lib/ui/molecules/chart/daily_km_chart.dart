import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/models/daily_distance.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DailyKmChart extends StatelessWidget {
  final List<DailyDistance> data;

  const DailyKmChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Text(AppCopy.current.noDataForTheSelectedPeriod);
    }

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: _buildBars(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return SizedBox.shrink();
                  }
                  return Text(AppCopy.date(data[index].day), style: TextStyle(fontSize: 10));
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  List<BarChartGroupData> _buildBars() {
    return List.generate(data.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [BarChartRodData(toY: data[index].km, width: 14, borderRadius: BorderRadius.circular(4))],
      );
    });
  }
}
