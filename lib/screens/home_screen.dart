import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../viewmodels/habit_view_model.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_ring.dart';
import '../widgets/confetti_overlay.dart';
import 'add_habit_screen.dart';
import 'month_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onHabitComplete(bool isAllDone) {
    // Play sound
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
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildHeader(context, viewModel),
                      const SizedBox(height: 32), // Increased spacing
                      _buildWeekRow(context, viewModel),
                      const SizedBox(height: 24),
                      Expanded(
                        child: _buildHabitList(context, viewModel),
                      ),
                    ],
                  ),
                ),
              ),
              ConfettiOverlay(controller: _confettiController),
              Positioned(
                bottom: 32,
                right: 16,
                left: 16,
                child: Center(
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddHabitScreen()),
                      );
                    },
                    backgroundColor: AppColors.primary, // Vibrant pink for Add button
                    foregroundColor: Colors.white,
                    label: const Text("Add Habit"),
                    icon: const Icon(Icons.add),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, HabitViewModel viewModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, MMM d').format(viewModel.selectedDate),
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "Your Habits",
              style: GoogleFonts.nunito(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MonthScreen()),
            );
          },
          icon: const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildWeekRow(BuildContext context, HabitViewModel viewModel) {
    // Generate dates for the week surrounding selectedDate (or just this current week?)
    // Requirement: "This Week". Usually implies current week (Mon-Sun) or rolling 7 days.
    // Let's do a rolling window centered or starting from mostly today? 
    // Simplest: Show the week containing the selected date.
    
    final date = viewModel.selectedDate;
    // Find Monday of this week
    final monday = date.subtract(Duration(days: date.weekday - 1));
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final dayDate = monday.add(Duration(days: index));
        final isSelected = isSameDay(dayDate, viewModel.selectedDate);
        final isToday = isSameDay(dayDate, DateTime.now());
        
        final progress = viewModel.getCompletionProgress(dayDate);
        final dayColor = AppColors.weekRainbow[index % AppColors.weekRainbow.length];
        
        return GestureDetector(
          onTap: () => viewModel.selectDate(dayDate),
          child: Column(
            children: [
              Container(
                decoration: isSelected
                    ? BoxDecoration(
                        border: Border.all(
                            color: dayColor, 
                            width: 2
                        ),
                        borderRadius: BorderRadius.circular(50),
                      )
                    : null,
                padding: const EdgeInsets.all(4),
                child: ProgressRing(
                  progress: progress,
                  backgroundColor: dayColor.withOpacity(0.5),
                  color: dayColor,
                  // Req: "Ring progress uses a gradient tint derived from the habit colors OR a single bright accent"
                  // Let's use a nice accent color, maybe dependent on progress or just static.
                  // Static for week row often looks cleaner. Let's use blue or primary text.
                  // Actually, let's use a dynamic color if possible, or just a nice teal.
                  // "This Week" row usually shows general completion. 
                  // Let's use AppColors.palette[4] (Indigo) or similar.
                  size: 40,
                  strokeWidth: 4,
                  child: Text(
                    DateFormat('d').format(dayDate),
                    style: GoogleFonts.nunito(
                      color: isSelected 
                          ? dayColor 
                          : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('E').format(dayDate).substring(0, 1),
                style: GoogleFonts.nunito(
                  color: isSelected 
                      ? dayColor 
                      : AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHabitList(BuildContext context, HabitViewModel viewModel) {
    final habits = viewModel.activeHabits;
    
    if (habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: AppColors.ringBackground),
            SizedBox(height: 16),
            Text(
              "No habits yet.",
              style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 16),
            ),
            Text(
              "Add your first habit to get started!",
              style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: habits.length + 1, // +1 for extra padding at bottom (FAB)
      itemBuilder: (context, index) {
        if (index == habits.length) {
          return const SizedBox(height: 80);
        }
        final habit = habits[index];
        final isCompleted = viewModel.isHabitCompleted(habit.id);
        final color = Color(habit.color);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: InkWell(
            onTap: () async {
              await viewModel.toggleCompletion(habit.id);
              if (!isCompleted) { 
                // Was not completed, now it is (optimistically or after await)
                // Re-check state from viewModel to be sure? 
                // toggleCompletion awaits, so state is updated.
                if (viewModel.isHabitCompleted(habit.id)) {
                   // Check for celebration
                   final progress = viewModel.getCompletionProgress(viewModel.selectedDate);
                   final isAllDone = progress == 1.0 && habits.isNotEmpty;
                   
                   _onHabitComplete(isAllDone);

                   if (isAllDone) {
                     _confettiController.play();
                   }
                }
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: isCompleted ? color : color.withOpacity(0.15), // Whole bar colored
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withOpacity(isCompleted ? 1.0 : 0.5),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Checkbox/Indicator
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted 
                          ? Colors.white.withOpacity(0.9) // White check circle
                          : Colors.transparent, 
                      border: Border.all(
                        color: isCompleted ? Colors.white : color,
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? Icon(Icons.check, color: color, size: 20)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      habit.name,
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  // Delete option (long press or icon? Requirement didn't specify delete, but good to have)
                  // For now, minimal.
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
