import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/habit_view_model.dart';
import '../utils/app_colors.dart';
import '../widgets/star_progress.dart';
import '../widgets/sparkle_widget.dart';
import 'package:google_fonts/google_fonts.dart';

class MonthScreen extends StatefulWidget {
  const MonthScreen({Key? key}) : super(key: key);

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  DateTime _focusedMonth = DateTime.now();

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month + offset,
        1,
      );
    });
  }

  bool _isCurrentMonth() {
    final now = DateTime.now();
    return _focusedMonth.year == now.year && _focusedMonth.month == now.month;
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
            child: Column(
              children: [
                AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedMonth),
                        style: GoogleFonts.nunito(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Only show forward chevron if not viewing current month
                      if (!_isCurrentMonth())
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textPrimary,
                          ),
                          onPressed: () => _changeMonth(1),
                        )
                      else
                        const SizedBox(
                          width: 48,
                        ), // Maintain spacing when hidden
                    ],
                  ),
                  centerTitle: true,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildHabitTrackingGrid(context, viewModel),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHabitTrackingGrid(
    BuildContext context,
    HabitViewModel viewModel,
  ) {
    final habits = viewModel.activeHabits;
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedMonth.year,
      _focusedMonth.month,
    );

    if (habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.grid_off,
              size: 64,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              "No habits to track",
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Add habits to see your tracking grid",
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    // Calculate dynamic sizing - day column is fixed, habits share remaining space
    final screenWidth =
        MediaQuery.of(context).size.width - 32; // Account for padding
    final dayColumnWidth =
        40.0; // Fixed width for day column to prevent wrapping
    final spacing = 4.0; // Minimal consistent spacing
    final habitColumns = habits.length;
    final totalSpacing =
        spacing * (habitColumns + 2); // Before day, between each, after last
    final availableWidthForHabits = screenWidth - dayColumnWidth - totalSpacing;
    final habitColumnWidth = availableWidthForHabits / habitColumns;
    final starSize = (habitColumnWidth * 0.5).clamp(12.0, 20.0);
    final circleSize = (habitColumnWidth * 0.55).clamp(14.0, 24.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with habit colors
        _buildHeaderRow(
          habits,
          dayColumnWidth,
          habitColumnWidth,
          circleSize,
          spacing,
        ),
        const SizedBox(height: 16),
        const Divider(height: 1),
        const SizedBox(height: 8),
        // Grid with days and stars
        Expanded(
          child: SingleChildScrollView(
            child: _buildGrid(
              viewModel,
              habits,
              daysInMonth,
              dayColumnWidth,
              habitColumnWidth,
              starSize,
              spacing,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderRow(
    List habits,
    double dayColumnWidth,
    double habitColumnWidth,
    double circleSize,
    double spacing,
  ) {
    return Row(
      children: [
        SizedBox(width: spacing),
        // Day column header
        SizedBox(
          width: dayColumnWidth,
          child: Center(
            child: Text(
              'Day',
              style: GoogleFonts.nunito(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        SizedBox(width: spacing),
        // Habit column headers - just colored circles, no names
        ...habits.map((habit) {
          final color = Color(habit.color);
          return Row(
            children: [
              Container(
                width: habitColumnWidth,
                child: Center(
                  child: Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.rainbowGradient,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: spacing),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildGrid(
    HabitViewModel viewModel,
    List habits,
    int daysInMonth,
    double dayColumnWidth,
    double habitColumnWidth,
    double starSize,
    double spacing,
  ) {
    final today = DateTime.now();
    final currentDay = today.day;
    final isCurrentMonth =
        _focusedMonth.year == today.year && _focusedMonth.month == today.month;

    // Only show days up to today if viewing current month, otherwise show all days
    final maxDay = isCurrentMonth ? currentDay : daysInMonth;

    return Column(
      children: List.generate(maxDay, (dayIndex) {
        // Count backwards from today/end of month
        final day = maxDay - dayIndex;
        final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
        final isToday = DateUtils.isSameDay(date, today);

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: isToday
                    ? LinearGradient(colors: AppColors.rainbowGradient)
                    : null,
                color: isToday ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                boxShadow: isToday
                    ? [
                        BoxShadow(
                          color: AppColors.rainbowGradient[2].withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(width: spacing),
                  // Day number
                  SizedBox(
                    width: dayColumnWidth,
                    child: Center(
                      child: Text(
                        day.toString(),
                        style: GoogleFonts.nunito(
                          color: isToday ? Colors.white : AppColors.textPrimary,
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: spacing),
                  // Stars for each habit
                  ...habits.map((habit) {
                    final progress = _getHabitProgressForDate(
                      viewModel,
                      habit,
                      date,
                    );
                    final color = Color(habit.color);

                    return Row(
                      children: [
                        Container(
                          width: habitColumnWidth,
                          child: Center(
                            child: StarProgress(
                              progress: progress,
                              color: color,
                              size: starSize,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
            if (isToday)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: SparkleWidget(show: true, color: Colors.white),
              ),
          ],
        );
      }),
    );
  }

  double _getHabitProgressForDate(
    HabitViewModel viewModel,
    dynamic habit,
    DateTime date,
  ) {
    final count = viewModel.getHabitCompletionCountForDate(habit.id, date);
    final progress = count / habit.targetCount;
    return progress.clamp(0.0, 1.0);
  }
}
