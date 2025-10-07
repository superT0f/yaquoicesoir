import 'package:flutter/material.dart';
import 'package:yaquoicesoir/screens/home_screen.dart';

void main() {
  runApp(const YaQuoiCeSoirApp());
}

class YaQuoiCeSoirApp extends StatelessWidget {
  const YaQuoiCeSoirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YaQuoiCeSoir',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: true,
    );
  }
}