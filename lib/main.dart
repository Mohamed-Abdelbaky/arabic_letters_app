import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/letter_data.dart';
import 'screens/letter_selection_screen.dart';
import 'screens/tracing_screen.dart';
import 'screens/reward_screen.dart';
import 'services/audio_service.dart';
import 'services/progress_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final prefs = await SharedPreferences.getInstance();
  await ProgressService.init(prefs);
  await AudioService.init();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Force RTL for Arabic
  runApp(const ArabicLettersApp());
}

class ArabicLettersApp extends StatelessWidget {
  const ArabicLettersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حروفي العربية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
      ],
      home: const LetterSelectionScreen(),
      routes: {
        '/tracing': (context) => const TracingScreen(),
        '/reward': (context) => const RewardScreen(),
      },
    );
  }
}