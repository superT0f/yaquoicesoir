import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:yaquoicesoir/services/api_service.dart';
import 'package:intl/intl.dart';

class Footer extends StatefulWidget {
  const Footer({super.key});

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  final ApiService _apiService = ApiService();
  String _version = 'v2.0.1 (15)';
  String? _lastUpdate;
  bool _isAndroid = false;

  @override
  void initState() {
    super.initState();
    _checkPlatform();
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    try {
      final status = await _apiService.getStatus();
      if (mounted) {
        setState(() {
          final lastUpdateStr = status['last_update'];
          if (lastUpdateStr != null) {
            final dateTime = DateTime.parse(lastUpdateStr);
            _lastUpdate = DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching status: $e');
    }
  }

  void _checkPlatform() {
    setState(() {
      _isAndroid = !kIsWeb;
    });
  }

  Future<void> _launchURL() async {
    const url = 'https://gitlab.com/SuperT0f/yaquoicesoir';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchAPKDownload(BuildContext context) async {
    const url = 'https://yaquoicesoir.prigent.site/flutter-apk/app-release.apk';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'ouvrir le lien de téléchargement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isAndroid) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _launchAPKDownload(context),
                icon: const Icon(Icons.android),
                label: const Text('📱 Télécharger l\'application Android'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Column(
            children: [
              GestureDetector(
                onTap: _launchURL,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("© 2025 YaQuoiCeSoir. Made with "),
                    const Icon(Icons.favorite, color: Colors.red, size: 16),
                    const Text(" by "),
                    Text(
                      "SuperT0f",
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              if (_lastUpdate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    "Dernière mise à jour : $_lastUpdate",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              Text(
                _version,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                  fontFamily: 'Monospace',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}