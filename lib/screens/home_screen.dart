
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
import 'habit_grid_screen.dart'; // Import the new grid screen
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
              // Background Gradient
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        // Color(0xFF2E1A47), // Deep Purple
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildHeader(context, viewModel),
                      const SizedBox(height: 24),
                      Expanded(
                        child: _buildHabitList(context, viewModel),
                      ),
                    ],
                  ),
                ),
              ),
              ConfettiOverlay(controller: _confettiController),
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
        Text(
          DateFormat('EEEE, MMM d').format(viewModel.selectedDate),
          style: GoogleFonts.nunito(
            color: AppColors.textPrimary, // Dark text
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HabitGridScreen()),
                );
              },
              icon: const Icon(Icons.calendar_month_rounded, color: AppColors.textPrimary), // Dark icon
              tooltip: "History Grid",
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddHabitScreen()),
                );
              },
              icon: const Icon(Icons.add, color: AppColors.textPrimary), // Dark icon
              tooltip: "Add Habit",
            ),
          ],
        ),
      ],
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

        return Dismissible(
          key: Key(habit.id),
          direction: DismissDirection.endToStart, 
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white, size: 30),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: Text("Delete Habit?", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
                  content: Text(
                    "Are you sure you want to delete '${habit.name}'?\n\nThis will also delete the history of this habit.",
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
          },
          onDismissed: (direction) {
            viewModel.deleteHabit(habit.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${habit.name} deleted")),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              onTap: () async {
                await viewModel.toggleCompletion(habit.id);
                if (!isCompleted) { 
                  // Was not completed, now it is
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
                  color: Colors.white.withOpacity(0.9), // White background
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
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
                            ? color // Filled with habit color when done
                            : Colors.transparent, 
                        border: Border.all(
                          color: color,
                          width: 2,
                        ),
                      ),
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        habit.name,
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary, // Keep text dark
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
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
