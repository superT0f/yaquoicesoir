import 'package:flutter/material.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TimelineColumn extends StatelessWidget {
  final String title;
  final List<Programme> programmes;
  final Function(Programme) onProgramTap; // Change this line too
  final Color color;

  const TimelineColumn({
    super.key,
    required this.title,
    required this.programmes,
    required this.onProgramTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          
          // Content
          Expanded(
            child: programmes.isEmpty
                ? const Center(
                    child: Text(
                      'Aucun programme',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: programmes.length,
                    itemBuilder: (context, index) {
                      return TimelineProgramItem(
                        programme: programmes[index],
                        onTap: () => onProgramTap(programmes[index]), // Pass the programme
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class TimelineProgramItem extends StatelessWidget {
  final Programme programme;
  final VoidCallback onTap; // This can remain VoidCallback since it doesn't need parameters

  const TimelineProgramItem({
    super.key,
    required this.programme,
    required this.onTap,
  });

  // ... rest of the TimelineProgramItem class remains the same
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ... rest of the build method remains the same
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: CachedNetworkImage(
                        imageUrl: _getChannelLogoUrl(programme.channelId),
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.tv, size: 12),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.tv, size: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      programme.channelName,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              
              // Time
              Text(
                _formatTime(programme.startTime),
                style: const TextStyle(
                  fontSize: 9,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              
              // Title
              Text(
                programme.title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              
              // Duration and category
              Row(
                children: [
                  Text(
                    '${programme.durationMinutes}min',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 2,
                    height: 2,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      programme.category,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.grey,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getChannelLogoUrl(String channelId) {
    final channelLogos = {
      'TF1.fr': 'https://yaquoicesoir.prigent.site/assets/channels/tf1.png',
      'France2.fr': 'https://yaquoicesoir.prigent.site/assets/channels/france2.png',
      'France3.fr': 'https://yaquoicesoir.prigent.site/assets/channels/france3.png',
      'CanalPlus.fr': 'https://yaquoicesoir.prigent.site/assets/channels/canalplus.png',
      'Arte.fr': 'https://yaquoicesoir.prigent.site/assets/channels/arte.png',
      'M6.fr': 'https://yaquoicesoir.prigent.site/assets/channels/m6.png',
      'TMC.fr': 'https://yaquoicesoir.prigent.site/assets/channels/tmc.png',
    };
    return channelLogos[channelId] ?? 'https://yaquoicesoir.prigent.site/assets/channels/placeholder.png';
  }
}