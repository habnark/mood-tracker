import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mood_tracker/constant/theme.dart';
import 'package:mood_tracker/screens/mood_tracker_screen.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor:            Colors.transparent,
      statusBarIconBrightness:   Brightness.light,
      systemNavigationBarColor:  AppColors.bg,
    ),
  );
  runApp(const MoodTrackerApp());
}

class MoodTrackerApp extends StatelessWidget {
  const MoodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);

    return MaterialApp(
      title:                    'Mood Tracker',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary:    AppColors.accent,
          surface:    AppColors.surface,
          background: AppColors.bg,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
          bodyColor:     AppColors.textPrimary,
          displayColor:  AppColors.textPrimary,
        ),
        // remove any default ink splash colour bleed
        splashFactory:    NoSplash.splashFactory,
        highlightColor:   Colors.transparent,
      ),
      home: const MoodTrackerScreen(),
    );
  }
}