import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CalorieRing extends StatelessWidget {
  final int caloriesToday;
  final int dailyGoal;

  const CalorieRing({
    super.key,
    required this.caloriesToday,
    required this.dailyGoal,
  });

  Color _getColor() {
    final double percentage = dailyGoal > 0 ? (caloriesToday / dailyGoal) : 0.0;
    if (percentage >= 1.0) {
      return Colors.green[400]!;
    } else if (percentage >= 0.5) {
      return Colors.amber[600]!;
    } else {
      return const Color(0xFF1D9E75); // App primary color
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color ringColor = _getColor();
    final double progress = dailyGoal > 0 ? (caloriesToday / dailyGoal) : 0.0;

    // Slice data
    final double filledValue = progress.clamp(0.0, 1.0);
    final double emptyValue = 1.0 - filledValue;

    return Center(
      child: Container(
        height: 220,
        width: 220,
        margin: const EdgeInsets.symmetric(vertical: 24),
        child: Stack(
          children: [
            PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 85,
                startDegreeOffset: 270,
                sections: [
                  if (filledValue > 0)
                    PieChartSectionData(
                      color: ringColor,
                      value: filledValue,
                      title: '',
                      radius: 18,
                      showTitle: false,
                    ),
                  if (emptyValue > 0)
                    PieChartSectionData(
                      color: Colors.grey[200]!,
                      value: emptyValue,
                      title: '',
                      radius: 14,
                      showTitle: false,
                    ),
                ],
              ),
            ),
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  key: ValueKey<int>(caloriesToday),
                  children: [
                    Text(
                      caloriesToday.toString(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'of $dailyGoal kcal',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
