import 'package:flutter/material.dart';
import '../models/workout_log.dart';

class ActivityCard extends StatelessWidget {
  final WorkoutLog log;

  const ActivityCard({super.key, required this.log});

  IconData _getIcon() {
    switch (log.exerciseType) {
      case 'Running':
        return Icons.directions_run;
      case 'Walking':
        return Icons.directions_walk;
      case 'Cycling':
        return Icons.directions_bike;
      case 'Gym':
        return Icons.fitness_center;
      case 'Yoga':
        return Icons.self_improvement;
      case 'Swimming':
        return Icons.pool;
      default:
        return Icons.sports;
    }
  }

  Color _getColor() {
    switch (log.exerciseType) {
      case 'Running':
        return Colors.red[400]!;
      case 'Walking':
        return Colors.green[400]!;
      case 'Cycling':
        return Colors.blue[400]!;
      case 'Gym':
        return Colors.orange[400]!;
      case 'Yoga':
        return Colors.purple[400]!;
      case 'Swimming':
        return Colors.cyan[400]!;
      default:
        return Colors.grey[600]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getIcon(),
            color: color,
            size: 24,
          ),
        ),
        title: Row(
          children: [
            Text(
              log.exerciseType,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            if (!log.isSynced) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber[200]?.withOpacity(0.3) ?? Colors.amber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Offline',
                  style: TextStyle(
                    color: Colors.amber[850] ?? Colors.amber[800],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${log.durationMins} mins • ${log.calories} kcal${log.steps > 0 ? ' • ${log.steps} steps' : ''}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
            if (log.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                log.notes,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Text(
          log.date,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
