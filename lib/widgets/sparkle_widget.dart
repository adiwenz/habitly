import 'package:flutter/material.dart';
import 'dart:math' as math;

class SparkleWidget extends StatefulWidget {
  final bool show;
  final Color color;

  const SparkleWidget({
    Key? key,
    required this.show,
    this.color = Colors.yellow,
  }) : super(key: key);

  @override
  State<SparkleWidget> createState() => _SparkleWidgetState();
}

class _SparkleWidgetState extends State<SparkleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.show) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: SparklePainter(
            progress: _animation.value,
            color: widget.color,
          ),
          size: const Size(40, 40),
        );
      },
    );
  }
}

class SparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity((1 - progress) * 0.8)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final sparkleSize = 3.0 + (progress * 2);

    // Draw 4 sparkles in a cross pattern
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) + (progress * math.pi / 4);
      final distance = 8 + (progress * 4);
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance;

      // Draw sparkle as a small diamond
      final path = Path();
      path.moveTo(x, y - sparkleSize);
      path.lineTo(x + sparkleSize / 2, y);
      path.lineTo(x, y + sparkleSize);
      path.lineTo(x - sparkleSize / 2, y);
      path.close();

      canvas.drawPath(path, paint);
    }

    // Draw center sparkle
    final centerPaint = Paint()
      ..color = color.withOpacity((1 - progress) * 1.0)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 2, centerPaint);
  }

  @override
  bool shouldRepaint(SparklePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
