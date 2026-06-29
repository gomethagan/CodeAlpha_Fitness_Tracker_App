import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/stat_tile.dart';
import '../widgets/calorie_ring.dart';
import '../widgets/weekly_bar_chart.dart';
import '../widgets/activity_card.dart';
import 'log_workout_screen.dart';
import 'history_screen.dart';
import 'goals_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String uid;

  const DashboardScreen({super.key, required this.uid});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _goalCalories = 500;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().loadDashboard();
    });
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _goalCalories = prefs.getInt('goal_calories') ?? 500;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayStr = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Fitness Tracker',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[850],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Set Goals',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GoalsScreen()),
              );
              if (!context.mounted) return;
              _loadGoals();
              context.read<DashboardController>().loadDashboard();
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HistoryScreen(uid: widget.uid)),
              );
              if (!context.mounted) return;
              context.read<DashboardController>().loadDashboard();
            },
          ),
        ],
      ),
      body: Consumer<DashboardController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => controller.loadDashboard(),
            color: const Color(0xFF1D9E75),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TODAY',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[500],
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          todayStr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[850],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        StatTile(
                          icon: Icons.local_fire_department,
                          label: 'Calories',
                          value: controller.totalCaloriesToday,
                          color: Colors.orange[600]!,
                        ),
                        StatTile(
                          icon: Icons.timer,
                          label: 'Minutes',
                          value: controller.totalMinutesToday,
                          color: Colors.blue[600]!,
                        ),
                        StatTile(
                          icon: Icons.directions_walk,
                          label: 'Steps',
                          value: controller.totalStepsToday,
                          color: Colors.green[600]!,
                        ),
                      ],
                    ),
                  ),
                  CalorieRing(
                    caloriesToday: controller.totalCaloriesToday,
                    dailyGoal: _goalCalories,
                  ),
                  WeeklyBarChart(
                    last7DaysLogs: controller.last7DaysLogs,
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      "Today's Workouts",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (controller.todayLogs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          "No workouts logged today.\nTap '+' to log your first activity!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.todayLogs.length,
                      itemBuilder: (context, index) {
                        final log = controller.todayLogs[index];
                        return ActivityCard(log: log);
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LogWorkoutScreen(uid: widget.uid),
            ),
          );
          if (!context.mounted) return;
          context.read<DashboardController>().loadDashboard();
        },
        backgroundColor: const Color(0xFF1D9E75),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
