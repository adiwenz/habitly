import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/habit.dart';
import 'models/daily_completion.dart';
import 'repositories/habit_repository.dart';
import 'repositories/completion_repository.dart';
import 'viewmodels/habit_view_model.dart';
import 'viewmodels/subscription_provider.dart';
import 'services/revenue_cat_service.dart';
import 'config/app_config.dart'; // Added this import
import 'screens/home_screen.dart';
import 'utils/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(DailyCompletionAdapter());
  
  // Open Boxes
  final habitBox = await Hive.openBox<Habit>('habits');
  final completionBox = await Hive.openBox<DailyCompletion>('completions');
  
  // Initialize app configuration
  await AppConfig().initialize(); // Added this line
  
  // Initialize RevenueCat SDK
  try {
    await RevenueCatService().initialize();
  } catch (e) {
    debugPrint('Failed to initialize RevenueCat: $e');
    // Continue app startup even if RevenueCat fails
  }
  
  // Setup System UI Overlay Style for cleaner look
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(
    MultiProvider(
      providers: [
        Provider<HabitRepository>(
          create: (_) => HabitRepository(habitBox),
        ),
        Provider<CompletionRepository>(
          create: (_) => CompletionRepository(completionBox),
        ),
        ChangeNotifierProxyProvider2<HabitRepository, CompletionRepository, HabitViewModel>(
          create: (context) => HabitViewModel(
            context.read<HabitRepository>(),
            context.read<CompletionRepository>(),
          ),
          update: (context, habitRepo, completionRepo, previous) => 
              previous ?? HabitViewModel(habitRepo, completionRepo),
        ),
        ChangeNotifierProvider<SubscriptionProvider>(
          create: (_) => SubscriptionProvider(RevenueCatService()),
        ),
      ],
      child: const HabitTrackerApp(),
    ),
  );
}

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.textPrimary,
          background: AppColors.background,
          surface: AppColors.surface,
        ),
        textTheme: GoogleFonts.nunitoTextTheme(Theme.of(context).textTheme),
        fontFamily: GoogleFonts.nunito().fontFamily,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent, // Disable Material 3 tint
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
