import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:yaquoicesoir/widgets/footer.dart';
import 'package:yaquoicesoir/widgets/program_card.dart';
import 'package:yaquoicesoir/widgets/loading_widget.dart';
import 'package:yaquoicesoir/utils/date_utils.dart' as date_utils;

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

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadProgrammes();
  }

  void _showProgramDetails(Programme programme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(programme.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${programme.channelName} • ${_formatTimeRange(programme.startTime, programme.stopTime)}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Text(
                programme.description.isEmpty
                    ? 'Aucune description disponible'
                    : programme.description,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(programme.category),
                    backgroundColor: _getCategoryColor(programme.category),
                  ),
                  Chip(
                    label: Text('${programme.durationMinutes} min'),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  String _formatTimeRange(DateTime start, DateTime stop) {
    return '${_formatTime(start)} - ${_formatTime(stop)}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Color _getCategoryColor(String category) {
    if (category.toLowerCase().contains('film')) return Colors.red[100]!;
    if (category.toLowerCase().contains('série')) return Colors.blue[100]!;
    if (category.toLowerCase().contains('sport')) return Colors.green[100]!;
    return Colors.blue[100]!;
  }

  Future<void> _loadProgrammes() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final programmes = await _apiService.getProgrammes(_selectedDate);
      setState(() {
        _programmes = programmes;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
      });
      _showErrorSnackbar('Loading Error : $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2025, 12, 31),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadProgrammes();
    }
  }

  void _onRefresh() async {
    await _loadProgrammes();
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📺 YaQuoiCeSoir'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        child: _buildBody(),
      ),
      bottomNavigationBar: const Footer(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _programmes.isEmpty) {
      return const LoadingWidget();
    }

    if (_hasError && _programmes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Vérifiez votre connexion internet',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadProgrammes,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_isLoading) {
      return const LoadingWidget();
    }

    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadProgrammes,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Programmes du ${date_utils.formatDisplayDate(_selectedDate)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${_programmes.length} programmes',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        // Liste des programmes
        Expanded(
          child: ListView.builder(
            itemCount: _programmes.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _showProgramDetails(_programmes[index]),
                child: ProgramCard(programme: _programmes[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}
