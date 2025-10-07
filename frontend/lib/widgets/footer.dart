import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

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
    // Show error message using the passed context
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
          // APK Download Button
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
          // Original footer content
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
        ],
      ),
    );
  }
}