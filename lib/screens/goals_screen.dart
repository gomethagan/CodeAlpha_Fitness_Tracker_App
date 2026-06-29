import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  double _calorieGoal = 500;
  double _minutesGoal = 45;
  double _stepsGoal = 8000;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _calorieGoal = (prefs.getInt('goal_calories') ?? 500).toDouble();
      _minutesGoal = (prefs.getInt('goal_minutes') ?? 45).toDouble();
      _stepsGoal = (prefs.getInt('goal_steps') ?? 8000).toDouble();
      _isLoading = false;
    });
  }

  Future<void> _saveGoals() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('goal_calories', _calorieGoal.toInt());
    await prefs.setInt('goal_minutes', _minutesGoal.toInt());
    await prefs.setInt('goal_steps', _stepsGoal.toInt());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Goals updated!'),
          backgroundColor: Color(0xFF1D9E75),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Goals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[850],
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Set your daily targets',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adjust sliders to customize your targets. The progress rings will update to match your goals.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Calories Goal
                  _buildSliderSection(
                    title: 'Daily Calories',
                    value: _calorieGoal,
                    min: 100,
                    max: 2000,
                    divisions: 38, // (2000 - 100) / 50 = 38 divisions
                    suffix: 'kcal',
                    color: Colors.orange[600]!,
                    onChanged: (val) {
                      setState(() {
                        _calorieGoal = val;
                      });
                    },
                  ),
                  const SizedBox(height: 28),

                  // Minutes Goal
                  _buildSliderSection(
                    title: 'Daily Workout Time',
                    value: _minutesGoal,
                    min: 10,
                    max: 180,
                    divisions: 34, // (180 - 10) / 5 = 34 divisions
                    suffix: 'mins',
                    color: Colors.blue[600]!,
                    onChanged: (val) {
                      setState(() {
                        _minutesGoal = val;
                      });
                    },
                  ),
                  const SizedBox(height: 28),

                  // Steps Goal
                  _buildSliderSection(
                    title: 'Daily Steps',
                    value: _stepsGoal,
                    min: 1000,
                    max: 20000,
                    divisions: 38, // (20000 - 1000) / 500 = 38 divisions
                    suffix: 'steps',
                    color: Colors.green[600]!,
                    onChanged: (val) {
                      setState(() {
                        _stepsGoal = val;
                      });
                    },
                  ),
                  const SizedBox(height: 48),

                  ElevatedButton(
                    onPressed: _saveGoals,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D9E75),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Goals',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSliderSection({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String suffix,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${value.toInt()} $suffix',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: color.withOpacity(0.12),
            thumbColor: color,
            overlayColor: color.withOpacity(0.2),
            valueIndicatorColor: color,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: '${value.toInt()}',
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
