// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'screen/splash/splash_screen.dart';
import 'screen/home/home_screen.dart';
import 'config/app_theme.dart';
import 'service/api_client.dart';

void main() => runApp(const MoodoraApp());

class MoodoraApp extends StatelessWidget {
  final Api? client;
  final bool skipSplash;
  const MoodoraApp({super.key, this.client, this.skipSplash = false});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Moodora',
    locale: const Locale('en'),
    theme: AppTheme.lightTheme,
    home: skipSplash ? HomeScreen(client: client) : const SplashScreen(),
    routes: {'/home': (_) => HomeScreen(client: client)},
  );
}
