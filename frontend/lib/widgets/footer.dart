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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GestureDetector(
        onTap: _launchURL,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("© 2025 YaQuoiCeSoir. Made with "),
            const Icon(Icons.favorite, color: Colors.red, size: 24),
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
    );
  }
}
