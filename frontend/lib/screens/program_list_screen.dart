import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:yaquoicesoir/models/programme.dart';
import 'package:yaquoicesoir/widgets/program_card.dart';

class ProgramListScreen extends StatelessWidget {
  final RefreshController refreshController;
  final List<Programme> programmes;
  final VoidCallback onRefresh;
  final Function(Programme) onProgramTap;

  const ProgramListScreen({
    super.key,
    required this.refreshController,
    required this.programmes,
    required this.onRefresh,
    required this.onProgramTap,
  });

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: refreshController,
      onRefresh: onRefresh,
      header: const ClassicHeader(
        idleText: 'Tirer pour rafraîchir',
        releaseText: 'Relâcher pour rafraîchir',
        refreshingText: 'Chargement...',
        completeText: 'Rafraîchissement terminé',
        failedText: 'Échec du rafraîchissement',
      ),
      child: programmes.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucun programme trouvé',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: programmes.length,
              itemBuilder: (context, index) {
                final programme = programmes[index];
                return ProgramCard(
                  programme: programme,
                  onTap: () => onProgramTap(programme),
                );
              },
            ),
    );
  }
}