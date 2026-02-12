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
                  backgroundColor: dayColor.withOpacity(0.8),
                  color: AppColors.darken(dayColor, 0.2),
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

    return ReorderableListView.builder(
      itemCount: habits.length + 1, // +1 for padding
      buildDefaultDragHandles: true, // Enable default long-press to drag
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < habits.length && newIndex <= habits.length) {
          viewModel.reorderHabits(oldIndex, newIndex);
        }
      },
      proxyDecorator: (child, index, animation) {
         return Material(
           color: Colors.transparent,
           child: child,
         );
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
                  _showMultiCountDialog(context, viewModel, habit, completionCount);
              } else {
                  await viewModel.toggleCompletion(habit.id);
                  // Check directly from VM after update to ensure consistency
                  if (viewModel.isHabitCompleted(habit.id) && !isCompleted) {
                       // Just completed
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          ? Colors.white.withOpacity(0.9) 
                          : Colors.transparent, 
                      border: Border.all(
                        color: isCompleted ? Colors.white : color,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? Icon(Icons.check, color: color, size: 20)
                          : (habit.targetCount > 1 
                              ? Text(
                                  "$completionCount",
                                  style: GoogleFonts.nunito(
                                    color: color, 
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12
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
                            color: isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (habit.targetCount > 1)
                          Text(
                            "Goal: $completionCount / ${habit.targetCount}",
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: isCompleted ? AppColors.textSecondary.withOpacity(0.7) : AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Dedicated Edit Button (Hamburger)
                  IconButton(
                    onPressed: () => _showEditDialog(context, viewModel, habit),
                    icon: Icon(
                      Icons.menu, // Hamburger icon
                      size: 20, 
                      color: isCompleted ? AppColors.textSecondary.withOpacity(0.6) : color.withOpacity(0.8)
                    ),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, HabitViewModel viewModel, dynamic habit) {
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text("Edit Habit", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Name",
                        labelStyle: GoogleFonts.nunito(color: AppColors.textSecondary),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.textSecondary)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                      ),
                      style: GoogleFonts.nunito(),
                    ),
                    const SizedBox(height: 24),
                    Text("Target per day", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton(
                            onPressed: () {
                                if(targetCount > 1) setState(() => targetCount--);
                            }, 
                            icon: Icon(Icons.remove_circle_outline, color: AppColors.textPrimary)
                        ),
                        Text("$targetCount", style: GoogleFonts.nunito(fontSize: 18)),
                         IconButton(
                            onPressed: () {
                                if(targetCount < 100) setState(() => targetCount++);
                            }, 
                            icon: Icon(Icons.add_circle_outline, color: AppColors.textPrimary)
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text("Color", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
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
                                        border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                                    ),
                                    child: isSelected ? Icon(Icons.check, size: 16, color: Colors.white) : null,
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
                               title: Text("Delete Habit?", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
                               content: Text("This will remove the habit and its history.", style: GoogleFonts.nunito()),
                               actions: [
                                   TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
                                   TextButton(
                                       onPressed: () {
                                           // Close confirm dialog
                                           Navigator.pop(ctx); 
                                           // Close edit dialog
                                           Navigator.pop(context);
                                           // Delete
                                           viewModel.deleteHabit(habit.id);
                                       }, 
                                       child: Text("Delete", style: GoogleFonts.nunito(color: Colors.red))
                                   ),
                               ],
                           )
                       );
                    },
                    child: Text("Delete", style: GoogleFonts.nunito(color: Colors.red)),
                ),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel", style: GoogleFonts.nunito(color: AppColors.textSecondary)),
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text("Save", style: GoogleFonts.nunito(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showMultiCountDialog(BuildContext context, HabitViewModel viewModel, dynamic habit, int currentCount) {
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          title: Text(habit.name, style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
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
                                              icon: Icon(Icons.remove_circle, color: AppColors.primary, size: 48),
                                          ),
                                          const SizedBox(width: 24),
                                          Text(
                                              "$tempCount / ${habit.targetCount}",
                                              style: GoogleFonts.nunito(fontSize: 32, fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(width: 24),
                                          IconButton(
                                              onPressed: () {
                                                  if (tempCount < habit.targetCount) {
                                                       setState(() => tempCount++);
                                                  }
                                              },
                                              icon: Icon(Icons.add_circle, color: AppColors.primary, size: 48),
                                          ),
                                      ],
                                  ),
                              ],
                          ),
                          actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text("Cancel", style: GoogleFonts.nunito(color: AppColors.textSecondary)),
                              ),
                              ElevatedButton(
                                  onPressed: () async {
                                      Navigator.pop(context);
                                      await viewModel.setHabitCompletionCount(habit.id, tempCount);
                                      
                                      // Check effects (sound/confetti)
                                      if (tempCount >= habit.targetCount && currentCount < habit.targetCount) {
                                           final progress = viewModel.getCompletionProgress(viewModel.selectedDate);
                                           final isAllDone = progress == 1.0;
                                           _onHabitComplete(isAllDone);
                                           if (isAllDone) _confettiController.play();
                                      }
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text("Save", style: GoogleFonts.nunito(color: Colors.white)),
                              ),
                          ],
                      );
                  }
              );
          }
      );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
