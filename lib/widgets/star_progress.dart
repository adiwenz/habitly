import 'package:flutter/material.dart';

class StarProgress extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final Color color;
  final double size;

  const StarProgress({
    Key? key,
    required this.progress,
    required this.color,
    this.size = 24,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (progress == 0.0) {
      return Icon(
        Icons.star_border,
        color: color.withOpacity(0.3),
        size: size,
      );
    } else if (progress >= 1.0) {
      return Icon(
        Icons.star,
        color: color,
        size: size,
      );
    } else {
      // Partial fill using stack
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Icon(
              Icons.star_border,
              color: color.withOpacity(0.3),
              size: size,
            ),
            ClipRect(
              clipper: _PartialStarClipper(progress),
              child: Icon(
                Icons.star,
                color: color,
                size: size,
              ),
            ),
          ],
        ),
      );
    }
  }
}

class _PartialStarClipper extends CustomClipper<Rect> {
  final double progress;

  _PartialStarClipper(this.progress);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * progress, size.height);
  }

  @override
  bool shouldReclip(_PartialStarClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
