import 'package:flutter/material.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/widgets/timeline_column.dart';

class TimelineScreen extends StatelessWidget {
  final List<Programme> programmes;
  final Function(Programme) onProgramTap; // Change from VoidCallback to Function(Programme)

  const TimelineScreen({
    super.key,
    required this.programmes,
    required this.onProgramTap,
  });

  @override
  Widget build(BuildContext context) {
    final primeTime1 = programmes.where((p) => p.primeTimeSlot == 1).toList();
    final primeTime2 = programmes.where((p) => p.primeTimeSlot == 2).toList();
    final primeTime3 = programmes.where((p) => p.primeTimeSlot == 3).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📺 Grille des Programmes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prime Time 1 (20:35 - 22:00)
                Expanded(
                  child: TimelineColumn(
                    title: 'Prime 1\n20:35 - 22:00',
                    programmes: primeTime1,
                    onProgramTap: onProgramTap, // Now this will work
                    color: Colors.red.shade100,
                  ),
                ),
                const SizedBox(width: 8),
                
                // Prime Time 2 (22:00 - 00:00)
                Expanded(
                  child: TimelineColumn(
                    title: 'Prime 2\n22:00 - 00:00',
                    programmes: primeTime2,
                    onProgramTap: onProgramTap,
                    color: Colors.orange.shade100,
                  ),
                ),
                const SizedBox(width: 8),
                
                // Prime Time 3 (00:00 - 02:00)
                Expanded(
                  child: TimelineColumn(
                    title: 'Prime 3\n00:00 - 02:00',
                    programmes: primeTime3,
                    onProgramTap: onProgramTap,
                    color: Colors.blue.shade100,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}