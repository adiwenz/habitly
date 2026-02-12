import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/habit_view_model.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_ring.dart';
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
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
                  onPressed: () => _changeMonth(-1),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_focusedMonth),
                  style: GoogleFonts.nunito(
                      color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.textPrimary),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildCalendarGrid(context, viewModel),
          ),
        );
      },
    );
  }

  Widget _buildCalendarGrid(BuildContext context, HabitViewModel viewModel) {
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final startingWeekday = firstDayOfMonth.weekday; // 1 = Mon, 7 = Sun

    // Adjust for Sunday start if needed, but let's stick to Mon-Sun as per ISO/Flutter default mostly
    // or standard calendar grid. 
    // Let's assume Mon start for consistency with "This Week" usually being Mon-Sun in many apps, 
    // or standard GridView. It's safe to just layout linearly with offset.
    
    // Calculate leading empty cells (if 1st is Wed (3), we need 2 empty cells: Mon, Tue)
    final leadingEmptyCells = startingWeekday - 1;

    return Column(
      children: [
        _buildWeekDaysHeader(),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: daysInMonth + leadingEmptyCells,
            itemBuilder: (context, index) {
              if (index < leadingEmptyCells) {
                return const SizedBox.shrink();
              }
              
              final day = index - leadingEmptyCells + 1;
              final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
              final progress = viewModel.getCompletionProgress(date);
              final isToday = DateUtils.isSameDay(date, DateTime.now());
              final isSelected = DateUtils.isSameDay(date, viewModel.selectedDate);

              final dayColor = AppColors.rainbow[day % AppColors.rainbow.length];

              return GestureDetector(
                onTap: () {
                  viewModel.selectDate(date);
                  Navigator.pop(context); // Return to home with new date
                },
                child: Container(
                  decoration: isSelected
                      ? BoxDecoration(
                          border: Border.all(
                              color: dayColor, 
                              width: 2
                          ),
                          borderRadius: BorderRadius.circular(50),
                        )
                      : null,
                  padding: const EdgeInsets.all(2), // slight padding for selection border
                  child: ProgressRing(
                    progress: progress,
                    backgroundColor: dayColor.withOpacity(0.2),
                    color: AppColors.darken(dayColor, 0.2),
                    size: 40, 
                    strokeWidth: 3,
                    child: Text(
                      day.toString(),
                      style: GoogleFonts.nunito(
                        color: isToday 
                            ? dayColor 
                            : (date.month != DateTime.now().month || date.year != DateTime.now().year) 
                              ? AppColors.textPrimary // Past/future months
                              : AppColors.textPrimary,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildWeekDaysHeader() {
    final weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weekDays.map((day) => 
        Expanded(
          child: Center(
            child: Text(
              day,
              style: GoogleFonts.nunito(
                  color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
          ),
        )
      ).toList(),
    );
  }
}
