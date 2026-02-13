import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../viewmodels/habit_view_model.dart';
import '../viewmodels/subscription_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/weekly_bar_progress.dart';
import '../widgets/premium_gate_widget.dart';
import 'add_habit_screen.dart';
import 'month_screen.dart';
import 'paywall_screen.dart';
import 'subscription_management_screen.dart';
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // const SizedBox(height: 8),

                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(context, viewModel),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    WeeklyBarProgress(
                      weekProgress: _getWeekProgress(viewModel),
                      dayColors: AppColors.weekRainbow,
                      selectedDate: viewModel.selectedDate,
                      onDayTap: (date) => _handleDayTap(context, viewModel, date),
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
        Expanded(
          child: Column(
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
              Row(
                children: [
                  Flexible(
                    child: Text(
                      "Your Habits",
                      style: GoogleFonts.nunito(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                ],
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Add habit button (on the right side)
            IconButton(
              onPressed: () => _handleAddHabit(context, viewModel),
              icon: const Icon(Icons.add, color: AppColors.primary),
              tooltip: 'Add Habit',
            ),
            // Calendar button with premium gate
            Consumer<SubscriptionProvider>(
              builder: (context, subscriptionProvider, _) {
                return IconButton(
                  onPressed: () => _handleCalendarTap(context, subscriptionProvider.hasProAccess),
                  icon: Icon(
                    Icons.calendar_month_rounded,
                    color: subscriptionProvider.hasProAccess ? AppColors.primary : AppColors.textSecondary,
                  ),
                  tooltip: subscriptionProvider.hasProAccess ? 'Calendar View' : 'Calendar View (Pro)',
                );
              },
            ),
            IconButton(
              onPressed: () => _showSettingsMenu(context),
              icon: const Icon(Icons.settings, color: AppColors.primary),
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

    final subscriptionProvider = Provider.of<SubscriptionProvider>(context);
    final hasProAccess = subscriptionProvider.hasProAccess;

    return ReorderableListView.builder(
      itemCount: habits.length + 1, // +1 for padding
      buildDefaultDragHandles: false, // Disable default long-press to drag
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < habits.length && newIndex <= habits.length) {
          // Adjust newIndex if necessary (ReorderableListView quirk)
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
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
          // Bottom padding, not draggable
          return SizedBox(key: const ValueKey('bottom_padding'), height: 80);
        }
        final habit = habits[index];
        final completionCount = viewModel.getHabitCompletionCount(habit.id);
        final isCompleted = completionCount >= habit.targetCount;
        final color = Color(habit.color);
        
        final isLocked = !hasProAccess && index >= 5; // Lock habits 6+ for free users

        Widget habitCard = Padding(
              key: ValueKey(habit.id),
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Opacity(
                opacity: isLocked ? 0.4 : 1.0, // Gray out locked habits
                child: InkWell(
                  onTap: isLocked 
                    ? () {
                        // Show upgrade dialog for locked habits
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            title: Row(
                              children: [
                                const Icon(Icons.star, color: Color(0xFFFFD700), size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  'Premium Feature',
                                  style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            content: Text(
                              'You have more than 5 habits. Upgrade to Happybit Pro to track unlimited habits!',
                              style: GoogleFonts.nunito(),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Maybe Later',
                                  style: GoogleFonts.nunito(color: AppColors.textSecondary),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const PaywallScreen(),
                                      fullscreenDialog: true,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Upgrade to Pro',
                                  style: GoogleFonts.nunito(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    : () async {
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
                  child: Stack(
                    children: [
                      AnimatedContainer(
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
                              icon: Icon(Icons.more_vert, color: isCompleted ? AppColors.textSecondary : AppColors.textPrimary),
                              onPressed: () => _showEditDialog(context, viewModel, habit),
                            ),
                          ],
                        ),
                      ),
                      // Lock icon overlay for locked habits
                      if (isLocked)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lock,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );

        if (isLocked) {
          return habitCard;
        }

        return ReorderableDragStartListener(
          index: index,
          key: ValueKey(habit.id),
          child: habitCard,
        );
      }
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

  void _handleDayTap(BuildContext context, HabitViewModel viewModel, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDay = DateTime(date.year, date.month, date.day);
    
    if (selectedDay.isAfter(today)) {
      // Show dialog for future dates
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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

  void _handleCalendarTap(BuildContext context, bool hasProAccess) {
    if (hasProAccess) {
      // Allow access to calendar view
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MonthScreen()),
      );
    } else {
      // Show premium upgrade dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.star, color: Color(0xFFFFD700), size: 28),
              const SizedBox(width: 12),
              Text(
                'Premium Feature',
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'Calendar view is a premium feature. Upgrade to Happybit Pro to unlock unlimited access to your habit history!',
            style: GoogleFonts.nunito(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Maybe Later',
                style: GoogleFonts.nunito(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaywallScreen(),
                    fullscreenDialog: true,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Upgrade to Pro',
                style: GoogleFonts.nunito(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }

  void _handleAddHabit(BuildContext context, HabitViewModel viewModel) {
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);
    final hasProAccess = subscriptionProvider.hasProAccess;
    final currentHabitCount = viewModel.habits.length;
    
    // Check if user has reached the free limit
    if (!hasProAccess && currentHabitCount >= 5) {
      // Show upgrade dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.star, color: Color(0xFFFFD700), size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Habit Limit Reached',
                  style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            'Free users can track up to 5 habits. Upgrade to Happybit Pro for unlimited habits and more premium features!',
            style: GoogleFonts.nunito(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Maybe Later',
                style: GoogleFonts.nunito(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaywallScreen(),
                    fullscreenDialog: true,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Upgrade to Pro',
                style: GoogleFonts.nunito(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    } else {
      // Allow adding habit
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddHabitScreen()),
      );
    }
  }

  void _showSettingsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer<SubscriptionProvider>(
          builder: (context, subscriptionProvider, _) {
            final hasProAccess = subscriptionProvider.hasProAccess;
            
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settings',
                      style: GoogleFonts.nunito(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Subscription Status
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: hasProAccess
                            ? const LinearGradient(
                                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                              )
                            : null,
                        color: hasProAccess ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasProAccess ? Icons.star : Icons.star_border,
                            color: hasProAccess ? Colors.white : AppColors.textSecondary,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasProAccess ? 'Happybit Pro' : 'Free Plan',
                                  style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: hasProAccess ? Colors.white : AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  hasProAccess
                                      ? 'You have access to all premium features'
                                      : 'Upgrade to unlock premium features',
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    color: hasProAccess
                                        ? Colors.white.withOpacity(0.9)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  hasProAccess ? 'Premium Plan' : 'Free Plan',
                                  style: GoogleFonts.nunito(
                                    fontSize: hasProAccess ? 16 : 14,
                                    fontWeight: hasProAccess ? FontWeight.bold : FontWeight.w600,
                                    color: hasProAccess ? const Color(0xFFFFD700) : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Upgrade to Pro button (only for free users)
                    if (!hasProAccess)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PaywallScreen(),
                                fullscreenDialog: true,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                'Upgrade to Pro',
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                      if (!hasProAccess) const SizedBox(height: 12),
                    
                    // Manage Plan (for everyone)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubscriptionManagementScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          hasProAccess ? 'Manage Subscription' : 'View Plans',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Restore Purchases
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () async {
                          try {
                            await subscriptionProvider.restorePurchases();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    subscriptionProvider.hasProAccess
                                        ? 'Purchases restored successfully!'
                                        : 'No purchases found to restore',
                                  ),
                                  backgroundColor: subscriptionProvider.hasProAccess
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to restore purchases: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          'Restore Purchases',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: AppColors.textSecondary,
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
      },
    );
  }
}
