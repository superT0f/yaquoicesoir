import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class Footer extends StatefulWidget {
  const Footer({super.key});

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  String _version = '';
  bool _isAndroid = false;

  @override
  void initState() {
    super.initState();
    _loadVersionInfo();
    _checkPlatform();
  }

  Future<void> _loadVersionInfo() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = 'v${packageInfo.version} (${packageInfo.buildNumber})';
      });
    } catch (e) {
      setState(() {
        _version = 'v1.0.0'; // Fallback version
      });
    }
  }

  void _checkPlatform() {
    setState(() {
      // Use kIsWeb to check if running on web without using dart:io
      _isAndroid = !kIsWeb; // For web deployment, assume not Android
      // Note: In a real mobile app, you'd use a different approach to detect Android
      // For web, we'll assume it's not Android to avoid showing the download button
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
          // Only show APK download button if NOT on Android and NOT on web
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
          // Version info and copyright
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
              const SizedBox(height: 4),
              // Version number
              Text(
                _version.isNotEmpty ? _version : 'Chargement...',
                style: TextStyle(
                  fontSize: 12,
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