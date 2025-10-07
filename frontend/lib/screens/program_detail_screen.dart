import 'package:flutter/material.dart';
import 'package:yaquoicesoir/models/programme.dart';

class ProgramDetailScreen extends StatelessWidget {
  final Programme programme;

  const ProgramDetailScreen({super.key, required this.programme});

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Color _getCategoryColor(BuildContext context, String category) {
    final colors = Theme.of(context).colorScheme;
    if (category.toLowerCase().contains('film')) return colors.errorContainer;
    if (category.toLowerCase().contains('série')) return colors.primaryContainer;
    if (category.toLowerCase().contains('sport')) return colors.tertiaryContainer;
    if (category.toLowerCase().contains('documentaire')) return colors.secondaryContainer;
    return colors.surfaceVariant;
  }

  Color _getPrimeTimeColor(int slot) {
    switch (slot) {
      case 1: return Colors.red.shade100;
      case 2: return Colors.orange.shade100;
      case 3: return Colors.blue.shade100;
      default: return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  programme.channelName.substring(0, 1),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      programme.channelName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${_formatTime(programme.startTime)} - ${_formatTime(programme.stopTime)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            programme.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            programme.description.isEmpty
                ? 'Aucune description disponible'
                : programme.description,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(programme.category),
                backgroundColor: _getCategoryColor(context, programme.category),
              ),
              Chip(
                label: Text('${programme.durationMinutes} min'),
              ),
              Chip(
                label: Text('Prime ${programme.primeTimeSlot}'),
                backgroundColor: _getPrimeTimeColor(programme.primeTimeSlot),
              ),
              Chip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 16),
                    const SizedBox(width: 4),
                    Text(programme.importanceScore.toStringAsFixed(1)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ),
        ],
      ),
    );
  }
}