import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/workout_log.dart';

class WeeklyBarChart extends StatefulWidget {
  final List<WorkoutLog> last7DaysLogs;

  const WeeklyBarChart({super.key, required this.last7DaysLogs});

  @override
  State<WeeklyBarChart> createState() => _WeeklyBarChartState();
}

class _WeeklyBarChartState extends State<WeeklyBarChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    // Generate dates for the last 7 days
    final today = DateTime.now();
    final List<DateTime> dates = List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    // Group calories by date string (YYYY-MM-DD)
    final Map<String, int> dailyCalories = {};
    for (final date in dates) {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      dailyCalories[dateStr] = 0;
    }

    for (final log in widget.last7DaysLogs) {
      if (dailyCalories.containsKey(log.date)) {
        dailyCalories[log.date] = (dailyCalories[log.date] ?? 0) + log.calories;
      }
    }

    // Build the bar groups
    final List<BarChartGroupData> barGroups = [];
    double maxVal = 500; // default minimum Y-axis max value

    for (int i = 0; i < 7; i++) {
      final date = dates[i];
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final double value = (dailyCalories[dateStr] ?? 0).toDouble();

      if (value > maxVal) {
        maxVal = value;
      }

      final isTouched = i == touchedIndex;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value,
              color: isTouched ? const Color(0xFF13674C) : const Color(0xFF1D9E75),
              width: 16,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxVal * 1.1,
                color: Colors.grey[100],
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  barTouchData: BarTouchData(
                    touchCallback: (FlTouchEvent event, barTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            barTouchResponse == null ||
                            barTouchResponse.spot == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                      });
                    },
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => Colors.grey[850]!,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final date = dates[group.x.toInt()];
                        final dayName = DateFormat('EEEE').format(date);
                        return BarTooltipItem(
                          '$dayName\n',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: '${rod.toY.toInt()} kcal',
                              style: TextStyle(
                                color: Colors.green[300],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final int index = value.toInt();
                          if (index < 0 || index >= 7) return const SizedBox();
                          final date = dates[index];
                          final label = DateFormat('E').format(date); // Mon, Tue, etc.
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 6,
                            child: Text(
                              label,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  gridData: const FlGridData(show: false),
                  barGroups: barGroups,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
