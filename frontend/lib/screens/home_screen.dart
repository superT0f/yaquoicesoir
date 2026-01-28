import 'package:flutter/material.dart';
import 'package:yaquoicesoir/screens/tv_guide_screen.dart';
import 'package:yaquoicesoir/views/podcast_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _initialPodcastId;
  bool _isLiveActive = true;

  @override
  void initState() {
    super.initState();
    int initialIndex = 0;
    try {
      final uri = Uri.base;
      if (uri.queryParameters.containsKey('podcast')) {
        initialIndex = 1;
        if (uri.fragment.isNotEmpty) {
          _initialPodcastId = int.tryParse(uri.fragment);
        }
      } else if (uri.fragment == 'podcast') {
        initialIndex = 1;
      }
    } catch (_) {
      // Ignore errors on platforms where Uri.base isn't what we expect
    }
    _tabController =
        TabController(length: 2, vsync: this, initialIndex: initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Row(
          children: [
            const Text(
              'YaQuoiCeSoir',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).primaryColor,
                labelColor: Theme.of(context).primaryColor,
                unselectedLabelColor: Colors.grey,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                indicatorSize: TabBarIndicatorSize.label,
                tabs: const [
                  Tab(
                    child: Text('TV', style: TextStyle(fontSize: 13)),
                  ),
                  Tab(
                    child: Text('Podcast', style: TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.local_fire_department,
                color: _isLiveActive ? Colors.orange : Colors.grey.shade400,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _isLiveActive = !_isLiveActive;
                });
              },
              tooltip:
                  _isLiveActive ? 'Désactiver le direct' : 'Activer le direct',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          TvGuideScreen(showAppBar: false, isLiveActive: _isLiveActive),
          PodcastView(initialPodcastId: _initialPodcastId),
        ],
      ),
    );
  }
}
