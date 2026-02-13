import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeeklyBarProgress extends StatelessWidget {
  final List<double> weekProgress; // 7 values, one per day (Mon-Sun), 0.0 to 1.0
  final List<Color> dayColors;
  final DateTime selectedDate;
  final Function(DateTime) onDayTap;

  const WeeklyBarProgress({
    Key? key,
    required this.weekProgress,
    required this.dayColors,
    required this.selectedDate,
    required this.onDayTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final dayDate = monday.add(Duration(days: index));
          final progress = weekProgress.length > index ? weekProgress[index].clamp(0.0, 1.0) : 0.0;
          final color = dayColors[index % dayColors.length];
          final isToday = _isSameDay(dayDate, now);
          final isSelected = _isSameDay(dayDate, selectedDate);
          
          return Expanded(
            child: GestureDetector(
              onTap: () => onDayTap(dayDate),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Bar
                  Container(
                    width: isToday ? 12 : 12,
                    height: _calculateBarHeight(progress),
                    decoration: BoxDecoration(
                      color: _getBarColor(color, progress),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: isToday
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.3),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Day label
                  Text(
                    DateFormat('E').format(dayDate).substring(0, 1),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected 
                          ? color 
                          : Colors.grey.shade500,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  // Today indicator dot
                  if (isToday)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const SizedBox(height: 6),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  double _calculateBarHeight(double progress) {
    const minHeight = 10.0;
    const maxHeight = 45.0;
    
    if (progress == 0.0) {
      return minHeight;
    }
    
    return minHeight + (progress * (maxHeight - minHeight));
  }

  Color _getBarColor(Color dayColor, double progress) {
    if (progress == 0.0) {
      return Colors.grey.shade300;
    }
    
    // Interpolate between a desaturated version and full color
    final desaturatedColor = Color.lerp(
      Colors.grey.shade400,
      dayColor,
      0.3,
    )!;
    
    return Color.lerp(desaturatedColor, dayColor, progress)!;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
