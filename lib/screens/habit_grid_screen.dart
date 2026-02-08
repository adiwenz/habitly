import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../viewmodels/habit_view_model.dart';
import '../utils/app_colors.dart';

class HabitGridScreen extends StatefulWidget {
  const HabitGridScreen({Key? key}) : super(key: key);

  @override
  State<HabitGridScreen> createState() => _HabitGridScreenState();
}

class _HabitGridScreenState extends State<HabitGridScreen> {
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onHabitComplete(bool isAllDone) {
    try {
      if (isAllDone) {
        _audioPlayer.play(AssetSource('sounds/success.wav'));
      } else {
        _audioPlayer.play(AssetSource('sounds/ding.wav'));
      }
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitViewModel>(
      builder: (context, viewModel, child) {
        final habits = viewModel.activeHabits;
        
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "History",
              style: GoogleFonts.nunito(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          extendBodyBehindAppBar: true,
          body: Stack(
            children: [
              // Background Gradient
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFADAD), // Pastel Red
                        Color(0xFFFFD6A5), // Pastel Orange
                        Color(0xFFFDFFB6), // Pastel Yellow
                        Color(0xFFCAFFBF), // Pastel Green
                        Color(0xFF9BF6FF), // Pastel Blue
                        Color(0xFFA0C4FF), // Pastel Indigo
                        Color(0xFFBDB2FF), // Pastel Violet
                        Color(0xFFFFC6FF), // Pastel Pink
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _buildGridHeader(context, viewModel, habits),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20), 
                        itemCount: 365, // Show last year of history
                        itemBuilder: (context, index) {
                          // Standardize date to avoid time issues
                          final now = DateTime.now();
                          final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: index));
                          return _buildDayRow(context, viewModel, habits, date, index);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGridHeader(BuildContext context, HabitViewModel viewModel, List<Habit> habits) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          // Date Column Header (Empty or Label)
          SizedBox(
            width: 80,
            child: Text(
              "DATE",
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary, // Dark text
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // Habit Columns
          for (var habit in habits)
            Expanded(
              child: GestureDetector(
                onLongPress: () => _confirmDelete(context, viewModel, habit),
                child: Container(
                  color: Colors.transparent, // Hit test target
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Tooltip(
                    message: habit.name,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(habit.color),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayRow(BuildContext context, HabitViewModel viewModel, List<Habit> habits, DateTime date, int index) {
    // Opacity fades for older days (simple logic: index 0 is 1.0, index 30 is 0.5?)
    final opacity = (1.0 - (index * 0.002)).clamp(0.4, 1.0); 

    final isToday = isSameDay(date, DateTime.now());
    
    return Opacity(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.black.withOpacity(0.05), width: 1), // Dark divider
          ),
          color: isToday ? Colors.white.withOpacity(0.3) : null, // Highlight today
        ),
        child: Row(
          children: [
            // Date Label
            SizedBox(
              width: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('E').format(date).toUpperCase(),
                    style: GoogleFonts.nunito(
                      color: isToday ? AppColors.textPrimary : AppColors.textSecondary, // Dark text
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat('MMM d').format(date),
                    style: GoogleFonts.nunito(
                      color: isToday ? AppColors.textPrimary : AppColors.textSecondary.withOpacity(0.7), // Dark text
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            // Habit Stars
            for (var habit in habits)
              Expanded(
                child: _buildStarCell(context, viewModel, habit, date),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStarCell(BuildContext context, HabitViewModel viewModel, Habit habit, DateTime date) {
    // Check if date is before habit creation (ignoring time)
    final creationDate = DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day);
    if (date.isBefore(creationDate)) {
      return const SizedBox(); // No star before creation
    }

    final isCompleted = viewModel.isHabitCompletedOnDate(habit.id, date);
    
    return GestureDetector(
      onTap: () async {
        await viewModel.toggleCompletionOnDate(habit.id, date);
        if (!isCompleted && viewModel.isHabitCompletedOnDate(habit.id, date)) {
          // Play sound only if toggling ON
           _onHabitComplete(false); // No "all done" check logic for grid yet, just ding
        }
      },
      child: Container(
        color: Colors.transparent, // Hit target
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
          child: isCompleted
              ? const Icon(
                  Icons.star_rounded,
                  key: ValueKey('filled'),
                  color: Color(0xFFFFD700), // Gold
                  size: 28,
                )
              : Icon(
                  Icons.star_outline_rounded,
                  key: const ValueKey('outline'),
                  color: Colors.black12, // Darker outline for light background
                  size: 28,
                ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, HabitViewModel viewModel, Habit habit) async {
     final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text("Delete '${habit.name}'?", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
          content: Text(
            "This will delete the habit and its entire history from the grid.\n\nAre you sure?",
            style: GoogleFonts.nunito(),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel", style: GoogleFonts.nunito(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                "Delete",
                style: GoogleFonts.nunito(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await viewModel.deleteHabit(habit.id);
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
