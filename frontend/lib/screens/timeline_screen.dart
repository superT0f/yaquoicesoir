import 'package:flutter/material.dart';
import 'package:yaquoicesoir/config/config.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TimelineScreen extends StatefulWidget {
  final List<Programme> programmes;
  final Function(Programme) onProgramTap;

  const TimelineScreen({
    super.key,
    required this.programmes,
    required this.onProgramTap,
  });

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  // Track visibility of prime time columns
  final Map<int, bool> _primeTimeVisibility = {
    1: true,
    2: true,
    3: true,
  };

  // Define the channel order
  static const List<String> channelOrder = [
    'TF1',
    'France 2',
    'France 3',
    'Canal+',
    'Arte',
    'M6',
    'TMC'
  ];

  void _togglePrimeTimeVisibility(int primeTimeSlot) {
    setState(() {
      _primeTimeVisibility[primeTimeSlot] =
          !_primeTimeVisibility[primeTimeSlot]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Group programmes by channel and prime time slot
    final Map<String, Map<int, List<Programme>>> programmesByChannelAndSlot =
        {};

    for (final programme in widget.programmes) {
      if (!programmesByChannelAndSlot.containsKey(programme.channelName)) {
        programmesByChannelAndSlot[programme.channelName] = {
          1: [],
          2: [],
          3: []
        };
      }
      programmesByChannelAndSlot[programme.channelName]![
              programme.primeTimeSlot]!
          .add(programme);
    }

    // Sort channels according to predefined order
    final sortedChannels = channelOrder
        .where((channel) => programmesByChannelAndSlot.containsKey(channel))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const Text(
          //   '📺 Grille des Programmes',
          //   style: TextStyle(
          //     fontSize: 20,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          // const SizedBox(height: 8),
          // Text(
          //   '${widget.programmes.length} programmes',
          //   style: TextStyle(
          //     fontSize: 14,
          //     color: Colors.grey[600],
          //   ),
          // ),
          const SizedBox(height: 16),

          // Prime Time Filter Header
          _buildPrimeTimeFilterHeader(),
          const SizedBox(height: 16),

          Expanded(
            child: ListView(
              children: [
                // Channels Timeline
                ...sortedChannels.map((channel) => _buildChannelSection(
                    context, channel, programmesByChannelAndSlot[channel]!)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimeTimeFilterHeader() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Text(
            //   '📅 Filtrer par créneau horaire',
            //   style: TextStyle(
            //     fontWeight: FontWeight.bold,
            //     fontSize: 16,
            //   ),
            // ),
            // const SizedBox(height: 12),

            // Timeline visualization
            Container(
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  // Timeline segments
                  _buildTimelineSegment(1, '20:35', '22:00', Colors.red),
                  _buildTimelineSegment(2, '22:00', '00:00', Colors.orange),
                  _buildTimelineSegment(3, '00:00', '02:00', Colors.blue),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Toggle buttons
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //   children: [
            //     _buildToggleButton(1, 'Prime 1 (20:35-22:00)'),
            //     _buildToggleButton(2, 'Prime 2 (22:00-00:00)'),
            //     _buildToggleButton(3, 'Prime 3 (00:00-02:00)'),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineSegment(
      int slot, String startTime, String endTime, Color color) {
    final isVisible = _primeTimeVisibility[slot] ?? true;

    return Expanded(
        child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: isVisible ? color : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: GestureDetector(
        onTap: () => _togglePrimeTimeVisibility(slot),
        child: Center(
          child: Text(
            '$startTime > $endTime',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isVisible ? Colors.white : Colors.grey.shade600,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildToggleButton(int slot, String label) {
    final isVisible = _primeTimeVisibility[slot] ?? true;
    final color = _getPrimeTimeColor(slot);

    return Flexible(
      child: GestureDetector(
        onTap: () => _togglePrimeTimeVisibility(slot),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isVisible ? color : Colors.transparent,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                size: 14,
                color: isVisible ? Colors.white : color,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  _getShortLabel(slot),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isVisible ? Colors.white : color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getShortLabel(int slot) {
    switch (slot) {
      case 1:
        return 'Prime 1';
      case 2:
        return 'Prime 2';
      case 3:
        return 'Prime 3';
      default:
        return 'Prime $slot';
    }
  }

  Widget _buildChannelSection(
    BuildContext context,
    String channelName,
    Map<int, List<Programme>> channelProgrammes,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Channel Header
            _buildChannelHeader(context, channelName, channelProgrammes),
            const SizedBox(height: 16),

            // Programmes Grid - Only show visible prime time slots
            _buildProgrammesGrid(channelProgrammes),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelHeader(
    BuildContext context,
    String channelName,
    Map<int, List<Programme>> channelProgrammes,
  ) {
    final totalProgrammes = channelProgrammes.values
        .fold(0, (sum, programmes) => sum + programmes.length);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Improved Channel Logo
          Container(
            width: 48, // Increased size
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Container(
                color: Colors.white, // Background for better visibility
                child: CachedNetworkImage(
                  imageUrl: _getChannelLogoUrl(channelName),
                  fit: BoxFit
                      .contain, // Changed to contain to prevent truncation
                  placeholder: (context, url) => Container(
                    color: Colors.grey.shade100,
                    child: const Icon(Icons.tv, size: 24, color: Colors.grey),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.shade100,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.tv, size: 20, color: Colors.grey),
                        Text(
                          channelName.substring(0, 2),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Channel Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  channelName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$totalProgrammes programme${totalProgrammes > 1 ? 's' : ''}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Prime time indicators
          _buildPrimeTimeIndicators(channelProgrammes),
        ],
      ),
    );
  }

  Widget _buildPrimeTimeIndicators(
      Map<int, List<Programme>> channelProgrammes) {
    return Row(
      children: [1, 2, 3].map((slot) {
        final hasProgrammes = channelProgrammes[slot]?.isNotEmpty ?? false;
        final isVisible = _primeTimeVisibility[slot] ?? true;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          child: Tooltip(
            message: 'Prime $slot (${_getPrimeTimeLabel(slot)})',
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: hasProgrammes && isVisible
                    ? _getPrimeTimeColor(slot)
                    : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(
                  color: hasProgrammes
                      ? _getPrimeTimeColor(slot)
                      : Colors.grey.shade400,
                  width: 1,
                ),
              ),
              child: hasProgrammes && !isVisible
                  ? const Icon(Icons.visibility_off,
                      size: 8, color: Colors.white)
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  String _getPrimeTimeLabel(int slot) {
    switch (slot) {
      case 1:
        return '20:35-22:00';
      case 2:
        return '22:00-00:00';
      case 3:
        return '00:00-02:00';
      default:
        return '';
    }
  }

  Widget _buildProgrammesGrid(Map<int, List<Programme>> channelProgrammes) {
    final visibleSlots =
        [1, 2, 3].where((slot) => _primeTimeVisibility[slot]!).toList();
    final visibleProgrammes = <Programme>[];

    for (final slot in visibleSlots) {
      if (channelProgrammes[slot] != null) {
        visibleProgrammes.addAll(channelProgrammes[slot]!);
      }
    }

    if (visibleProgrammes.isEmpty) {
      return _buildEmptyProgrammesState();
    }

    // Dynamic grid configuration based on visible slots
    final crossAxisCount = _calculateOptimalColumnCount(visibleSlots.length);
    final childAspectRatio = _calculateAspectRatio(visibleSlots.length);

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: visibleProgrammes.length,
      itemBuilder: (context, index) {
        return _buildOptimizedProgrammeCard(visibleProgrammes[index]);
      },
    );
  }

  int _calculateOptimalColumnCount(int visibleSlotCount) {
    switch (visibleSlotCount) {
      case 1:
        return 2; // More columns when only one slot is visible
      case 2:
        return 3; // Balanced layout for two slots
      case 3:
        return 3; // Original layout for three slots
      default:
        return 2;
    }
  }

  double _calculateAspectRatio(int visibleSlotCount) {
    switch (visibleSlotCount) {
      case 1:
        return 0.65; // Wider cards when more space is available
      case 2:
        return 0.7; // Slightly wider
      case 3:
        return 0.75; // Original aspect ratio
      default:
        return 0.7;
    }
  }

  Widget _buildEmptyProgrammesState() {
    final visibleCount = _primeTimeVisibility.values.where((v) => v).length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.filter_alt_off,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              visibleCount == 0
                  ? 'Tous les créneaux sont masqués'
                  : 'Aucun programme pour les créneaux visibles',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              visibleCount == 0
                  ? 'Activez au moins un créneau dans le filtre'
                  : 'Essayez de changer de date ou de chaîne',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            if (visibleCount == 0) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    _primeTimeVisibility[1] = true;
                    _primeTimeVisibility[2] = true;
                    _primeTimeVisibility[3] = true;
                  });
                },
                icon: const Icon(Icons.visibility),
                label: const Text('Afficher tous les créneaux'),
              ),
            ],
          ],
        ),
      ),
    );
  }

// Update the _buildOptimizedProgrammeCard method
  Widget _buildOptimizedProgrammeCard(Programme programme) {
    final visibleSlotCount = _primeTimeVisibility.values.where((v) => v).length;
    final isWideLayout = visibleSlotCount <= 2;

    return GestureDetector(
      onTap: () => widget.onProgramTap(programme),
      child: Card(
        elevation: 2,
        child: Stack(
          children: [
            // Programme Image - Full card background
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: programme.programIconUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      _buildPlaceholderContent(programme, isWideLayout),
                  errorWidget: (context, url, error) =>
                      _buildPlaceholderContent(programme, isWideLayout),
                ),
              ),
            ),

            // Content overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.6),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top section - Time and prime time indicator
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _formatTime(programme.startTime),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getPrimeTimeColor(programme.primeTimeSlot)
                                  .withOpacity(0.9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'P${programme.primeTimeSlot}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Bottom section - Title and metadata
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            programme.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(
                                  blurRadius: 4,
                                  color: Colors.black87,
                                ),
                              ],
                            ),
                            maxLines: isWideLayout ? 3 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 4),

                          // Metadata row
                          Row(
                            children: [
                              // Duration
                              Text(
                                '${programme.durationMinutes}min',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 2,
                                      color: Colors.black87,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Category
                              Expanded(
                                child: Text(
                                  programme.category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 2,
                                        color: Colors.black87,
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              // Rating
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 12, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text(
                                    programme.importanceScore
                                        .toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 2,
                                          color: Colors.black87,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderContent(Programme programme, bool isWideLayout) {
    return Container(
      color: Colors.grey.shade200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getCategoryIcon(programme.categoryType),
            size: isWideLayout ? 40 : 32,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              programme.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: isWideLayout ? 12 : 11,
                fontWeight: FontWeight.bold,
              ),
              maxLines: isWideLayout ? 3 : 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            programme.category,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPrimeTimeColor(int slot) {
    switch (slot) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String categoryType) {
    switch (categoryType) {
      case 'film':
        return Icons.movie;
      case 'series':
        return Icons.tv;
      case 'sport':
        return Icons.sports;
      case 'documentary':
        return Icons.document_scanner;
      case 'news':
        return Icons.article;
      default:
        return Icons.live_tv;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _getChannelLogoUrl(String channelName) {
    final channelMap = {
      'TF1': '${AppConfig.assetsBaseUrl}/tf1.png',
      'France 2': '${AppConfig.assetsBaseUrl}/france2.png',
      'France 3': '${AppConfig.assetsBaseUrl}/france3.png',
      'Canal+': '${AppConfig.assetsBaseUrl}/canalplus.png',
      'Arte': '${AppConfig.assetsBaseUrl}/arte.png',
      'M6': '${AppConfig.assetsBaseUrl}/m6.png',
      'TMC': '${AppConfig.assetsBaseUrl}/tmc.png',
    };

    // Try exact match first
    if (channelMap.containsKey(channelName)) {
      return channelMap[channelName]!;
    }

    // Try partial match
    for (final key in channelMap.keys) {
      if (channelName.contains(key) || key.contains(channelName)) {
        return channelMap[key]!;
      }
    }

    // Fallback to placeholder
    return '${AppConfig.assetsBaseUrl}/placeholders/default.jpg';
  }
}
