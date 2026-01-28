import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yaquoicesoir/config/config.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/channels.dart';

class TimelineScreen extends StatefulWidget {
  final List<Programme> programmes;
  final String searchQuery;
  final Function(Programme) onProgramTap;
  final bool isLiveActive;
  final DateTime selectedDate;

  const TimelineScreen({
    super.key,
    required this.programmes,
    required this.onProgramTap,
    required this.selectedDate,
    this.searchQuery = '',
    this.isLiveActive = true,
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
  final List<String> channelOrder = Channels.channelNames;

  @override
  Widget build(BuildContext context) {
    // Group programmes by channel and prime time slot
    final Map<String, Map<int, List<Programme>>> programmesByChannelAndSlot =
        {};

    final filteredProgrammes = widget.programmes.where((p) {
      if (widget.searchQuery.isEmpty) return true;
      final query = widget.searchQuery.toLowerCase();
      return p.title.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
    }).toList();

    for (final programme in filteredProgrammes) {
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
          // _buildPrimeTimeFilterHeader(),
          // const SizedBox(height: 5),
          Expanded(
            child: ListView(
              children: [
                // Channels Timeline
                ...sortedChannels.asMap().entries.map((entry) {
                  final index = entry.key;
                  final channel = entry.value;
                  return _buildChannelSection(
                    context,
                    channel,
                    programmesByChannelAndSlot[channel]!,
                    index,
                  );
                }),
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

// Update _buildChannelSection to be more compact and support alternating alignment
  Widget _buildChannelSection(
    BuildContext context,
    String channelName,
    Map<int, List<Programme>> channelProgrammes,
    int index,
  ) {
    final isEven = index % 2 == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 2),
      elevation: 0.2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Channel Header with Alternating Alignment
            _buildCompactChannelHeader(
                context, channelName, channelProgrammes, isEven),
            if (widget.isLiveActive) _buildFlameTimeline(),
            const SizedBox(height: 2),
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
    bool alignRight,
  ) {
    final channelConfig = Channels.getByName(channelName);
    final hasLiveUrl = channelConfig?.liveUrl?.isNotEmpty ?? false;
    final onTap = hasLiveUrl
        ? () {
            final liveUrl = channelConfig!.liveUrl!;
            launchUrl(Uri.parse(liveUrl));
          }
        : null;

    final channelId = channelProgrammes.values
            .firstWhere((programmes) => programmes.isNotEmpty, orElse: () => [])
            .isNotEmpty
        ? channelProgrammes.values
            .firstWhere((programmes) => programmes.isNotEmpty)[0]
            .channelId
        : '';

    final logoContainer = Container(
      width: 26, // Even smaller
      height: 26,
      margin: EdgeInsets.only(
        left: alignRight ? 4 : 0,
        right: alignRight ? 0 : 4,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: CachedNetworkImage(
          imageUrl: _getChannelLogoUrl(channelId),
          fit: BoxFit.contain,
          placeholder: (context, url) => const SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(strokeWidth: 1),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.tv, size: 10),
        ),
      ),
    );

    final directButton = (hasLiveUrl && widget.isLiveActive)
        ? SizedBox(
            height: 20, // Even smaller
            child: FilledButton.icon(
              onPressed: () => onTap!(),
              icon: const Icon(Icons.live_tv, size: 10),
              label: const Text('Direct',
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: Row(
        mainAxisAlignment:
            alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: alignRight
            ? [directButton, logoContainer]
            : [logoContainer, directButton],
      ),
    );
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

    // Ensure we fill at least [crossAxisCount] items to show placeholders if needed
    final displayCount = visibleProgrammes.length < crossAxisCount
        ? crossAxisCount
        : visibleProgrammes.length;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 1,
        mainAxisSpacing: 1,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: displayCount,
      itemBuilder: (context, index) {
        if (index < visibleProgrammes.length) {
          return _buildOptimizedProgrammeCard(visibleProgrammes[index]);
        } else {
          // Improved placeholder for missing programs
          return _buildMissingProgrammePlaceholder();
        }
      },
    );
  }

  Widget _buildMissingProgrammePlaceholder() {
    return Card(
      elevation: 0,
      color: Colors.grey.withOpacity(0.05),
      margin: const EdgeInsets.all(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: Colors.grey.withOpacity(0.1), width: 0.5),
      ),
      child: const Center(
        child: Icon(Icons.tv_off, size: 16, color: Colors.grey),
      ),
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
        return 1.8;
      case 2:
        return 2.0;
      case 3:
        return 2.2;
      default:
        return 2.0;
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
        elevation: 0.2, // Even lower elevation
        margin: const EdgeInsets.all(0.5), // Minimal margin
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
                    imageUrl:
                        '${AppConfig.baseUrl}/images/progs/${programme.id}.png',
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
                      Colors.black.withValues(alpha: .7),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: .8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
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
                                fontSize: 10, // Reduced from 12
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (_isLive(programme))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 3, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: const Text(
                                'DIRECT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 7, // Reduced from 8
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 3, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade800,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              '${programme.durationMinutes}m',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10, // Reduced from 12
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
                          Row(children: [
                            // Title
                            Text(
                              programme.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9, // Reduced from 10
                                fontWeight: FontWeight.w600,
                                shadows: [
                                  Shadow(
                                    blurRadius: 3,
                                    color: Colors.black87,
                                  ),
                                ],
                              ),
                              maxLines: 2, // Fixed to 2 to avoid overflow
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _getCategoryIcon(programme.category),
                              size: 14, // Reduced from 20
                              color: Colors.grey.shade400,
                            ),
                          ]),
                          if (_isLive(programme)) ...[
                            const SizedBox(height: 4),
                            _buildLiveProgressBar(programme),
                          ],

                          const SizedBox(height: 2), // Reduced spacing
                          // Metadata row
                          Row(
                            children: [
                              Text(
                                programme.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 7, // Reduced from 8
                                  fontWeight: FontWeight.w500,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 1,
                                      color: Colors.black87,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 2),
                              // Rating
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 7, color: Colors.amber),
                                  const SizedBox(width: 1),
                                  Text(
                                    programme.importanceScore
                                        .toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 7, // Reduced from 8
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 1,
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
    final String category = programme.category.toLowerCase();
    String placeholderUrl = AppConfig.placeholderImages['default']!;

    if (category.contains('film'))
      placeholderUrl = AppConfig.placeholderImages['film']!;
    else if (category.contains('série') || category.contains('series'))
      placeholderUrl = AppConfig.placeholderImages['series']!;
    else if (category.contains('sport'))
      placeholderUrl = AppConfig.placeholderImages['sport']!;
    else if (category.contains('documentaire'))
      placeholderUrl = AppConfig.placeholderImages['documentary']!;
    else if (category.contains('news') || category.contains('journal'))
      placeholderUrl = AppConfig.placeholderImages['news']!;

    return Container(
      color: const Color(0xFF0A0A0A), // Dark night background
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: placeholderUrl,
            fit: BoxFit.cover,
            color: Colors.black.withOpacity(0.3), // Darken the image further
            colorBlendMode: BlendMode.darken,
            placeholder: (context, url) => const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 1),
              ),
            ),
            errorWidget: (context, url, error) =>
                const Icon(Icons.tv_off, color: Colors.grey),
          ),
          // Gradient overlay for text readability
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.8),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  programme.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isWideLayout ? 11 : 9,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  programme.category,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isWideLayout ? 9 : 7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'film':
        return Icons.movie;
      case 'série':
      case 'series':
        return Icons.tv_outlined;
      case 'sport':
        return Icons.sports;
      case 'magazine':
        return Icons.menu_book;
      case 'documentaire':
        return Icons.book_rounded;
      case 'musique':
        return Icons.music_note;
      case 'divertissement':
        return Icons.theater_comedy;
      case 'jeunesse':
        return Icons.child_care;
      case 'news':
      case 'actualites':
      case 'journal':
        return Icons.article;
      default:
        return Icons.live_tv;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _getChannelLogoUrl(String channelId) {
    return AppConfig.channelLogos[channelId] ??
        '${AppConfig.assetsBaseUrl}/placeholder.png';
  }

  bool _isLive(Programme programme) {
    final now = DateTime.now();
    return now.isAfter(programme.startTime) && now.isBefore(programme.endTime);
  }

  Widget _buildLiveProgressBar(Programme programme) {
    final now = DateTime.now();
    final total = programme.durationMinutes * 60;
    final elapsed = now.difference(programme.startTime).inSeconds;
    final progress = (elapsed / total).clamp(0.0, 1.0);

    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildFlameTimeline() {
    final now = DateTime.now();
    final today = widget.selectedDate;

    // Only show if it's today
    if (today.year != now.year ||
        today.month != now.month ||
        today.day != now.day) {
      return const SizedBox.shrink();
    }

    final startTime = DateTime(now.year, now.month, now.day, 19, 45);
    final endTime =
        DateTime(now.year, now.month, now.day, 23, 59); // End of night

    if (now.isBefore(startTime) || now.isAfter(endTime)) {
      return const SizedBox.shrink();
    }

    final totalMinutes = endTime.difference(startTime).inMinutes;
    final currentMinutes = now.difference(startTime).inMinutes;
    final progress = (currentMinutes / totalMinutes).clamp(0.0, 1.0);

    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(1),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The background track
          Container(
            height: 2,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          // The glowing progress
          FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.redAccent],
                ),
                borderRadius: BorderRadius.circular(1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.6),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          // The Flame "Cursor"
          Positioned(
            left: 0,
            right: 0,
            top: -6,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.local_fire_department,
                      color: Colors.orangeAccent,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
