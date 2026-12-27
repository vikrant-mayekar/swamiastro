import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/screens/auth_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';

void main() {
  runApp(const SwamiAstroApp());
}

class SwamiAstroApp extends StatelessWidget {
  const SwamiAstroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Builder(
        builder: (context) {
          final palette = context.watch<AppState>().palette;
          return MaterialApp(
            title: 'Swami Astro',
            debugShowCheckedModeBanner: false,
            theme: buildSwamiTheme(palette),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
