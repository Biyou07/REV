import 'package:flutter/material.dart';

/// A stateless widget that displays a numbered tile with wood texture.
/// 
/// Displays a number (1-15) on a wood-textured background with blue borders.
/// If [number] is null, displays an empty tile.
class NumberTile extends StatelessWidget {
  /// The number to display on the tile. Null for empty tile.
  final int? number;

  /// Creates a [NumberTile] widget.
  /// 
  /// [number] must be between 1 and 15, or null for empty tile.
  const NumberTile({
    super.key,
    this.number,
  }) : assert(
          number == null || (number >= 1 && number <= 15),
          'Number must be between 1 and 15, or null',
        );

  /// Creates a wood-textured decoration.
  /// 
  /// Uses a gradient to simulate wood grain texture with horizontal grain pattern.
  BoxDecoration _buildWoodDecoration() {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE8D5B7), // Light beige
          Color(0xFFD4A574), // Light brown
          Color(0xFFC19A6B), // Medium brown
          Color(0xFFB8956A), // Darker brown
          Color(0xFFC19A6B), // Medium brown
          Color(0xFFD4A574), // Light brown
        ],
        stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
      ),
      border: Border.all(
        color: Colors.blue,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(2.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _buildWoodDecoration(),
      child: number == null
          ? const SizedBox.shrink()
          : Center(
              child: Text(
                number.toString(),
                style: const TextStyle(
                  fontSize: 32.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
    );
  }
}

