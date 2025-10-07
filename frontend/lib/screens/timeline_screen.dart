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
          // const SizedBox(height: 16),

          // Prime Time Filter Header
          _buildPrimeTimeFilterHeader(),
          const SizedBox(height: 5),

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

// In frontend/lib/screens/timeline_screen.dart

// Replace the _buildPrimeTimeFilterHeader method with this optimized version
  Widget _buildPrimeTimeFilterHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 0),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          // Compact timeline visualization with integrated toggle functionality
          Container(
            height: 20, // Slightly increased to accommodate one-line format
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                _buildPrimeTimeSegment(1, '20:35-22:00', Colors.red),
                _buildPrimeTimeSegment(2, '22:00-00:00', Colors.orange),
                _buildPrimeTimeSegment(3, '00:00-02:00', Colors.blue),
              ],
            ),
          ),
          // const SizedBox(height: 8),
          // Status indicator
          _buildVisibilityStatus(),
        ],
      ),
    );
  }

// Even more compact version with shorter labels
  Widget _buildPrimeTimeSegment(int slot, String timeRange, Color color) {
    final isVisible = _primeTimeVisibility[slot] ?? true;

    // Use shorter time range for better fit
    final shortTimeRange = timeRange
        .replaceAll('20:35-22:00', '20h35')
        .replaceAll('22:00-00:00', '22h00')
        .replaceAll('00:00-02:00', '00h00');

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0),
        decoration: BoxDecoration(
          color: isVisible ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _togglePrimeTimeVisibility(slot),
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Compact icon and text
                  Icon(
                    isVisible ? Icons.visibility : Icons.visibility_off,
                    size: 10,
                    color: isVisible ? Colors.white : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    shortTimeRange,
                    style: TextStyle(
                      color: isVisible ? Colors.white : Colors.grey.shade600,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

// Add this helper method to show current visibility status
  Widget _buildVisibilityStatus() {
    final visibleCount = _primeTimeVisibility.values.where((v) => v).length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (visibleCount == 0) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                _primeTimeVisibility[1] = true;
                _primeTimeVisibility[2] = true;
                _primeTimeVisibility[3] = true;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Tout afficher',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

// Remove the old _buildTimelineSegment and _buildCompactToggleButton methods entirely

// Update the _togglePrimeTimeVisibility method if it exists, or add it:
  void _togglePrimeTimeVisibility(int primeTimeSlot) {
    setState(() {
      _primeTimeVisibility[primeTimeSlot] =
          !_primeTimeVisibility[primeTimeSlot]!;
    });
  }

// Update _buildChannelSection to be more compact
  Widget _buildChannelSection(
    BuildContext context,
    String channelName,
    Map<int, List<Programme>> channelProgrammes,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12), // Reduced margin
      elevation: 1, // Lower elevation
      child: Padding(
        padding: const EdgeInsets.all(12), // Reduced padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Channel Header
            _buildCompactChannelHeader(context, channelName, channelProgrammes),
            const SizedBox(height: 12), // Reduced spacing
            // Programmes Grid
            _buildProgrammesGrid(channelProgrammes),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactChannelHeader(
    BuildContext context,
    String channelName,
    Map<int, List<Programme>> channelProgrammes,
  ) {
    return Row(
      children: [
        // Compact Channel Logo
        Container(
          width: 36, // Smaller size
          height: 36,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: CachedNetworkImage(
              imageUrl: _getChannelLogoUrl(channelName),
              fit: BoxFit.contain,
              placeholder: (context, url) => Container(
                color: Colors.grey.shade100,
                child: const Icon(Icons.tv, size: 16, color: Colors.grey),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.tv, size: 14, color: Colors.grey),
                    Text(
                      channelName.substring(0, 2),
                      style: const TextStyle(
                        fontSize: 8,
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
        _buildCompactPrimeTimeIndicators(channelProgrammes),
      ],
    );
  }

  Widget _buildCompactPrimeTimeIndicators(
      Map<int, List<Programme>> channelProgrammes) {
    return Row(
      children: [1, 2, 3].map((slot) {
        final hasProgrammes = channelProgrammes[slot]?.isNotEmpty ?? false;
        final isVisible = _primeTimeVisibility[slot] ?? true;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 1),
          child: Tooltip(
            message: 'Prime $slot (${_getPrimeTimeLabel(slot)})',
            child: Container(
              width: 10, // Smaller size
              height: 10,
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
                      size: 6, color: Colors.white)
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

  Widget _buildOptimizedProgrammeCard(Programme programme) {
    final visibleSlotCount = _primeTimeVisibility.values.where((v) => v).length;
    final isWideLayout = visibleSlotCount <= 2;

    return GestureDetector(
      onTap: () => widget.onProgramTap(programme),
      child: Card(
        elevation: 1, // Lower elevation
        margin: const EdgeInsets.all(2), // Reduced margin
        child: Stack(
          children: [
            // Programme Image - Full card background
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6), // Smaller radius
                child: Hero(
                  tag:
                      'program-image-${programme.channelId}-${programme.startTime}',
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
            ),

            // Content overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6), // Reduced padding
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
                                horizontal: 4, vertical: 1), // Reduced padding
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              _formatTime(programme.startTime),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8, // Smaller font
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: _getPrimeTimeColor(programme.primeTimeSlot)
                                  .withOpacity(0.9),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              'P${programme.primeTimeSlot}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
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
                              fontSize: 10, // Smaller font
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

                          const SizedBox(height: 2), // Reduced spacing

                          // Metadata row
                          Row(
                            children: [
                              // Duration
                              Text(
                                '${programme.durationMinutes}min',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8, // Smaller font
                                  fontWeight: FontWeight.w500,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 2,
                                      color: Colors.black87,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 4), // Reduced spacing

                              // Rating
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 8,
                                      color: Colors.amber), // Smaller icon
                                  const SizedBox(width: 1),
                                  Text(
                                    programme.importanceScore
                                        .toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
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
