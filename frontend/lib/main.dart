import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // Add this import
import 'package:yaquoicesoir/screens/home_screen.dart';

void main() async {
  await initializeDateFormatting('fr_FR', null);
  runApp(const YaQuoiCeSoirApp());
}

class YaQuoiCeSoirApp extends StatelessWidget {
  const YaQuoiCeSoirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YaQuoiCeSoir - Programme TV & Podcasts',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
          surface: const Color(0xFF0A0A0A),
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        cardColor: const Color(0xFF161616),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
