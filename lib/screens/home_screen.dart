import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../viewmodels/habit_view_model.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_ring.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/weekly_bar_progress.dart';
import '../widgets/sparkle_widget.dart';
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
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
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
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topLeft,
                radius: 1.5,
                colors: AppColors.backgroundGradientColors,
                stops: AppColors.backgroundGradientStops,
              ),
            ),
            child: Stack(
              children: [
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 8),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [_buildHeader(context, viewModel)],
                        ),
                      ),
                      const SizedBox(height: 16),
                      WeeklyBarProgress(
                        weekProgress: _getWeekProgress(viewModel),
                        dayColors: AppColors.weekRainbow,
                        selectedDate: viewModel.selectedDate,
                        onDayTap: (date) =>
                            _handleDayTap(context, viewModel, date),
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: _buildHabitList(context, viewModel),
                        ),
                      ),
                    ],
                  ),
                ),
                ConfettiOverlay(controller: _confettiController),
                Positioned(
                  bottom: 32,
                  right: 16,
                  left: 16,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.buttonGradientStart,
                            AppColors.buttonGradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.buttonGradientStart.withOpacity(
                              0.3,
                            ),
                            blurRadius: 12,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: FloatingActionButton.extended(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddHabitScreen(),
                            ),
                          );
                        },
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        foregroundColor: Colors.white,
                        label: const Text("Add Habit"),
                        icon: const Icon(Icons.add),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
          icon: const Icon(
            Icons.calendar_month_rounded,
            color: AppColors.primary,
          ),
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
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: AppColors.ringBackground,
            ),
            SizedBox(height: 16),
            Text(
              "No habits yet.",
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            Text(
              "Add your first habit to get started!",
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      itemCount: habits.length + 1, // +1 for padding
      buildDefaultDragHandles: true, // Enable default long-press to drag
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < habits.length && newIndex <= habits.length) {
          viewModel.reorderHabits(oldIndex, newIndex);
        }
      },
      proxyDecorator: (child, index, animation) {
        return Material(color: Colors.transparent, child: child);
      },
      itemBuilder: (context, index) {
        if (index == habits.length) {
          return SizedBox(key: const ValueKey('bottom_padding'), height: 80);
        }
        final habit = habits[index];
        final completionCount = viewModel.getHabitCompletionCount(habit.id);
        final isCompleted = completionCount >= habit.targetCount;
        final color = Color(habit.color);

        return Padding(
          key: ValueKey(habit.id),
          padding: const EdgeInsets.only(bottom: 12.0),
          child: InkWell(
            onTap: () async {
              if (habit.targetCount > 1) {
                _showMultiCountDialog(
                  context,
                  viewModel,
                  habit,
                  completionCount,
                );
              } else {
                await viewModel.toggleCompletion(habit.id);
                // Check directly from VM after update to ensure consistency
                if (viewModel.isHabitCompleted(habit.id) && !isCompleted) {
                  // Just completed
                  final progress = viewModel.getCompletionProgress(
                    viewModel.selectedDate,
                  );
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isCompleted
                    ? null
                    : Border.all(color: Colors.grey.shade200, width: 1.5),
                gradient: isCompleted
                    ? LinearGradient(
                        colors: AppColors.rainbowGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: isCompleted
                        ? AppColors.rainbowGradient[2].withOpacity(0.3)
                        : Colors.grey.withOpacity(0.05),
                    blurRadius: isCompleted ? 16 : 4,
                    spreadRadius: isCompleted ? 3 : 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                children: [
                  Row(
                    children: [
                      // Checkbox/Indicator
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: isCompleted
                                ? color.withOpacity(0.4)
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: isCompleted
                              ? ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppColors.accentGradientStart,
                                      AppColors.accentGradientEnd,
                                    ],
                                  ).createShader(bounds),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                )
                              : (habit.targetCount > 1
                                    ? Text(
                                        "$completionCount",
                                        style: GoogleFonts.nunito(
                                          color: color,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      )
                                    : null),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: isCompleted
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            if (habit.targetCount > 1)
                              Text(
                                "Goal: $completionCount / ${habit.targetCount}",
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: isCompleted
                                      ? AppColors.textSecondary.withOpacity(0.7)
                                      : AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Dedicated Edit Button (Hamburger)
                      IconButton(
                        onPressed: () =>
                            _showEditDialog(context, viewModel, habit),
                        icon: Icon(
                          Icons.menu, // Hamburger icon
                          size: 20,
                          color: isCompleted
                              ? AppColors.textSecondary.withOpacity(0.6)
                              : color.withOpacity(0.8),
                        ),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  // Sparkles for completed habits
                  if (isCompleted)
                    Positioned(
                      right: 40,
                      top: 0,
                      bottom: 0,
                      child: SparkleWidget(
                        show: true,
                        color: AppColors.rainbowGradient[4],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(
    BuildContext context,
    HabitViewModel viewModel,
    dynamic habit,
  ) {
    // Assuming habit is type Habit
    final nameController = TextEditingController(text: habit.name);
    Color selectedColor = Color(habit.color);
    int targetCount = habit.targetCount;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                "Edit Habit",
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Name",
                        labelStyle: GoogleFonts.nunito(
                          color: AppColors.textSecondary,
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                      ),
                      style: GoogleFonts.nunito(),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Target per day",
                      style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (targetCount > 1) setState(() => targetCount--);
                          },
                          icon: Icon(
                            Icons.remove_circle_outline,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          "$targetCount",
                          style: GoogleFonts.nunito(fontSize: 18),
                        ),
                        IconButton(
                          onPressed: () {
                            if (targetCount < 100)
                              setState(() => targetCount++);
                          },
                          icon: Icon(
                            Icons.add_circle_outline,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Color",
                      style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: AppColors.palette.map((color) {
                        final isSelected = selectedColor.value == color.value;
                        return GestureDetector(
                          onTap: () => setState(() => selectedColor = color),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primary,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    // Delete functionality
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(
                          "Delete Habit?",
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text(
                          "This will remove the habit and its history.",
                          style: GoogleFonts.nunito(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () {
                              // Close confirm dialog
                              Navigator.pop(ctx);
                              // Close edit dialog
                              Navigator.pop(context);
                              // Delete
                              viewModel.deleteHabit(habit.id);
                            },
                            child: Text(
                              "Delete",
                              style: GoogleFonts.nunito(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    "Delete",
                    style: GoogleFonts.nunito(color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.nunito(color: AppColors.textSecondary),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      habit.name = nameController.text;
                      habit.color = selectedColor.value;
                      habit.targetCount = targetCount;
                      viewModel.updateHabit(habit);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Save",
                    style: GoogleFonts.nunito(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showMultiCountDialog(
    BuildContext context,
    HabitViewModel viewModel,
    dynamic habit,
    int currentCount,
  ) {
    int tempCount = currentCount;
    // Ensure tempCount doesn't exceed targetCount by default or handle logic strictly?
    // Let's just allow free range up to target + some buffer if needed?
    // Usually capped at target.

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isCompleted = tempCount >= habit.targetCount;

            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                habit.name,
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Log progress for today",
                    style: GoogleFonts.nunito(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (tempCount > 0) {
                            setState(() => tempCount--);
                          }
                        },
                        icon: Icon(
                          Icons.remove_circle,
                          color: AppColors.primary,
                          size: 48,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Text(
                        "$tempCount / ${habit.targetCount}",
                        style: GoogleFonts.nunito(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        onPressed: () {
                          if (tempCount < habit.targetCount) {
                            setState(() => tempCount++);
                          }
                        },
                        icon: Icon(
                          Icons.add_circle,
                          color: AppColors.primary,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.nunito(color: AppColors.textSecondary),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await viewModel.setHabitCompletionCount(
                      habit.id,
                      tempCount,
                    );

                    // Check effects (sound/confetti)
                    if (tempCount >= habit.targetCount &&
                        currentCount < habit.targetCount) {
                      final progress = viewModel.getCompletionProgress(
                        viewModel.selectedDate,
                      );
                      final isAllDone = progress == 1.0;
                      _onHabitComplete(isAllDone);
                      if (isAllDone) _confettiController.play();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Save",
                    style: GoogleFonts.nunito(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _handleDayTap(
    BuildContext context,
    HabitViewModel viewModel,
    DateTime date,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDay = DateTime(date.year, date.month, date.day);

    if (selectedDay.isAfter(today)) {
      // Show dialog for future dates
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            "Future Date",
            style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
          ),
          content: Text(
            "You cannot edit habits for future dates.",
            style: GoogleFonts.nunito(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "OK",
                style: GoogleFonts.nunito(color: AppColors.primary),
              ),
            ),
          ],
        ),
      );
    } else {
      // Allow selection for today and past dates
      viewModel.selectDate(date);
    }
  }

  List<double> _getWeekProgress(HabitViewModel viewModel) {
    // Get Monday of the current week
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    // Calculate progress for each day of the week (Mon-Sun)
    return List.generate(7, (index) {
      final dayDate = monday.add(Duration(days: index));
      return viewModel.getCompletionProgress(dayDate);
    });
  }
}
