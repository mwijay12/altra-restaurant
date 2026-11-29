import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class AltraAdminApp extends StatelessWidget {
  const AltraAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Altra Studio',
      debugShowCheckedModeBanner: false,
      theme: buildAltraTheme(),
      home: const SplashScreen(),
    );
  }
}
