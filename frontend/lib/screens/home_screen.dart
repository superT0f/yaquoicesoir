import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:yaquoicesoir/utils/date_utils.dart' as date_utils;
import 'package:yaquoicesoir/widgets/footer.dart';
import 'package:yaquoicesoir/widgets/loading_widget.dart';
import 'package:yaquoicesoir/widgets/channel_filter.dart';
import 'package:yaquoicesoir/widgets/date_selector.dart';
import 'package:yaquoicesoir/screens/program_list_screen.dart';
import 'package:yaquoicesoir/screens/timeline_screen.dart';
import 'package:yaquoicesoir/screens/program_detail_screen.dart';
import '../config/channels.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RefreshController _refreshController = RefreshController();
  final ApiService _apiService = ApiService();
  late DateTime _selectedDate;
  List<Programme> _programmes = [];
  bool _isLoading = false;
  bool _hasError = false;
  Set<String> _selectedChannels = {};
  int _currentViewIndex = 1; // 0 = List, 1 = Timeline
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

  void _onRefresh() async {
    await _loadProgrammes();
    _refreshController.refreshCompleted();
  }

  void _onDateChanged(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _loadProgrammes();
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
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📺 YaQuoiCeSoir'),
            const SizedBox(height: 2),
            Text(
              _buildCompactDateDisplay(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Move view mode selector to actions for better space usage
        actions: [
          // Compact view mode selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                // View mode toggle as compact icons
                _buildCompactViewModeSelector(),
                const SizedBox(width: 8),
                ChannelFilter(
                  selectedChannels: _selectedChannels,
                  onFilterChanged: _onFilterChanged,
                  availableChannels: _availableChannels,
                ),
                DateSelector(
                  selectedDate: _selectedDate,
                  onDateChanged: _onDateChanged,
                ),
              ],
            ),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: const Footer(),
    );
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

  Widget _buildCompactViewModeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // List view button
          IconButton(
            icon: Icon(
              Icons.list,
              color: _currentViewIndex == 0
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _currentViewIndex = 0;
              });
            },
            tooltip: 'Vue liste',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          // Timeline view button
          IconButton(
            icon: Icon(
              Icons.view_timeline,
              color: _currentViewIndex == 1
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _currentViewIndex = 1;
              });
            },
            tooltip: 'Vue timeline',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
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

    return _currentViewIndex == 0
        ? ProgramListScreen(
            refreshController: _refreshController,
            programmes: _filteredProgrammes,
            onRefresh: _onRefresh,
            onProgramTap: _showProgramDetails,
          )
        : TimelineScreen(
            programmes: _filteredProgrammes,
            onProgramTap: _showProgramDetails,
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
      lastDate: DateTime(2025, 12, 31),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (picked != null && picked != _selectedDate) {
      _onDateChanged(picked);
    }
  }
}
