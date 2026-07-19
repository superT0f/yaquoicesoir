import 'package:flutter/material.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:yaquoicesoir/utils/date_utils.dart' as date_utils;
import 'package:yaquoicesoir/widgets/loading_widget.dart';
import 'package:yaquoicesoir/widgets/channel_filter.dart';
import 'package:yaquoicesoir/widgets/date_selector.dart';
import 'package:yaquoicesoir/screens/timeline_screen.dart';
import 'package:yaquoicesoir/screens/program_detail_screen.dart';
import '../config/channels.dart';

class TvGuideScreen extends StatefulWidget {
  final bool showAppBar;
  final bool isLiveActive;
  const TvGuideScreen({
    super.key,
    this.showAppBar = true,
    this.isLiveActive = true,
  });

  @override
  State<TvGuideScreen> createState() => _TvGuideScreenState();
}

class _TvGuideScreenState extends State<TvGuideScreen> {
  final ApiService _apiService = ApiService();
  late DateTime _selectedDate;
  List<Programme> _programmes = [];
  bool _isLoading = false;
  bool _hasError = false;
  Set<String> _selectedChannels = {};
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  List<String> _availableChannels = Channels.channelNames;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadProgrammes();
  }

  Future<void> _loadProgrammes() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final programmes = await _apiService.getProgrammes(_selectedDate);
      if (!mounted) return;

      setState(() {
        _programmes = programmes;
        // Update available channels from fetched programmes
        _updateAvailableChannels(programmes);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
      _showErrorSnackbar('Erreur de chargement : $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _updateAvailableChannels(List<Programme> programmes) {
    final channelNames = programmes.map((p) => p.channelName).toSet().toList()
      ..sort();

    setState(() {
      _availableChannels = channelNames;
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Réessayer',
          onPressed: _loadProgrammes,
        ),
      ),
    );
  }

  void _onDateChanged(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _loadProgrammes();
  }

  void _shiftDate(int days) {
    _onDateChanged(_selectedDate.add(Duration(days: days)));
  }

  void _onFilterChanged(Set<String> selectedChannels) {
    setState(() {
      _selectedChannels = selectedChannels;
    });
  }

  void _showProgramDetails(Programme programme) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProgramDetailScreen(programme: programme),
      ),
    );
  }

  List<Programme> get _filteredProgrammes {
    if (_selectedChannels.isEmpty) return _programmes;

    return _programmes.where((programme) {
      return _selectedChannels.contains(programme.channelName);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = Column(
      children: [
        // Compact header row with date and filters
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: Theme.of(context).colorScheme.inversePrimary.withOpacity(0.3),
          child: Row(
            children: [
              // Previous day
              if (!_isSearching)
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: () => _shiftDate(-1),
                  tooltip: 'Jour précédent',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              // Date display
              Expanded(
                child: _isSearching
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Rechercher...',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        style: const TextStyle(fontSize: 14),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      )
                    : InkWell(
                        onTap: () => _showDateSelector(context),
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 4),
                          child: Text(
                            _buildCompactDateDisplay(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
              ),
              // Next day
              if (!_isSearching)
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: () => _shiftDate(1),
                  tooltip: 'Jour suivant',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              // Action buttons
              if (_isSearching)
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    setState(() {
                      _isSearching = false;
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                IconButton(
                  icon: const Icon(Icons.search, size: 20),
                  onPressed: () {
                    setState(() {
                      _isSearching = true;
                    });
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              const SizedBox(width: 4),
              ChannelFilter(
                selectedChannels: _selectedChannels,
                onFilterChanged: _onFilterChanged,
                availableChannels: _availableChannels,
              ),
              const SizedBox(width: 4),
              DateSelector(
                selectedDate: _selectedDate,
                onDateChanged: _onDateChanged,
              ),
            ],
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );

    if (widget.showAppBar) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('📺 YaQuoiCeSoir'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: bodyContent,
      );
    } else {
      return bodyContent;
    }
  }

  String _buildCompactDateDisplay() {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    if (_selectedDate.year == today.year &&
        _selectedDate.month == today.month &&
        _selectedDate.day == today.day) {
      return "Aujourd'hui • ${date_utils.formatDisplayDate(_selectedDate)}";
    } else if (_selectedDate.year == tomorrow.year &&
        _selectedDate.month == tomorrow.month &&
        _selectedDate.day == tomorrow.day) {
      return 'Demain • ${date_utils.formatDisplayDate(_selectedDate)}';
    } else if (_selectedDate.year == yesterday.year &&
        _selectedDate.month == yesterday.month &&
        _selectedDate.day == yesterday.day) {
      return 'Hier • ${date_utils.formatDisplayDate(_selectedDate)}';
    } else {
      return date_utils.formatDisplayDate(_selectedDate);
    }
  }

  Widget _buildBody() {
    if (_isLoading && _programmes.isEmpty) {
      return const LoadingWidget();
    }

    if (_hasError && _programmes.isEmpty) {
      return _buildErrorWidget();
    }

    return _buildContent();
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const LoadingWidget();
    }

    if (_hasError) {
      return _buildErrorWidget();
    }

    if (_filteredProgrammes.isEmpty) {
      return _buildEmptyWidget();
    }

    return RefreshIndicator(
      onRefresh: _loadProgrammes,
      child: TimelineScreen(
        programmes: _filteredProgrammes,
        onProgramTap: _showProgramDetails,
        searchQuery: _searchQuery,
        isLiveActive: widget.isLiveActive,
        selectedDate: _selectedDate,
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Impossible de charger les programmes. Vérifiez votre connexion internet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _loadProgrammes,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _showDateSelector(context),
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Changer de date'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun programme trouvé',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedChannels.isEmpty
                ? 'Aucun programme disponible pour cette date'
                : 'Aucun programme pour les chaînes sélectionnées',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          if (_selectedChannels.isNotEmpty) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedChannels.clear();
                });
              },
              child: const Text('Afficher toutes les chaînes'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showDateSelector(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (picked != null && picked != _selectedDate) {
      _onDateChanged(picked);
    }
  }
}
