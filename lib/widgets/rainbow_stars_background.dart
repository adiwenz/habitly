import 'dart:math';
import 'package:flutter/material.dart';

class RainbowStarsBackground extends StatelessWidget {
  const RainbowStarsBackground({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        children: List.generate(30, (index) {
          final random = Random(index); // Deterministic seeds based on index
          return Positioned(
            left: random.nextDouble() * MediaQuery.of(context).size.width,
            top: random.nextDouble() * MediaQuery.of(context).size.height,
            child: Opacity(
              opacity: 0.4 + (random.nextDouble() * 0.4), // Random opacity 0.4 - 0.8
              child: Icon(
                Icons.star_rounded,
                size: 16 + (random.nextDouble() * 24), // Random size 16 - 40
                color: _getRainbowColor(random.nextInt(7)),
              ),
            ),
          );
        }),
      ),
    );
  }

  Color _getRainbowColor(int index) {
    const colors = [
      Color(0xFFFFADAD), // Pastel Red
      Color(0xFFFFD6A5), // Pastel Orange
      Color(0xFFFDFFB6), // Pastel Yellow
      Color(0xFFCAFFBF), // Pastel Green
      Color(0xFF9BF6FF), // Pastel Blue
      Color(0xFFA0C4FF), // Pastel Indigo
      Color(0xFFBDB2FF), // Pastel Violet
    ];
    return colors[index % colors.length];
  }
}
