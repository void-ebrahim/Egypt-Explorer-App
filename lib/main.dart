import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_colors.dart';
import 'core/supabase_config.dart';
import 'screens/splash/splash_screen.dart';

/// App entry point.
///   1. Connect to the Supabase backend.
///   2. Start the app on the Splash screen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const EgyptExplorerApp());
}

class EgyptExplorerApp extends StatelessWidget {
  const EgyptExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Egypt Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // One font for the whole app (declared in pubspec.yaml).
        fontFamily: 'Manrope',
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.gold, primary: AppColors.navy),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.gold),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
