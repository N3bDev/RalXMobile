import 'package:flutter/material.dart';

import 'config/theme.dart';
import 'screens/main_menu_screen.dart';

class RalxApp extends StatelessWidget {
  const RalxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RalX',
      debugShowCheckedModeBanner: false,
      theme: RalxTheme.themeData,
      home: const MainMenuScreen(),
    );
  }
}
