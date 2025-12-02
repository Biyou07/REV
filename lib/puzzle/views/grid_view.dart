import 'package:flutter/material.dart';
import '../widgets/number_tile.dart';

/// A stateless widget that displays a 4x4 grid of numbered tiles (1-15).
/// 
/// The last cell (bottom-right) is empty, creating a 15-puzzle layout.
/// Each tile has a wood-textured background with blue borders.
class PuzzleGridView extends StatelessWidget {
  /// Creates a [PuzzleGridView] widget.
  const PuzzleGridView({super.key});

  /// Generates the list of numbers for the grid (1-15, with null for empty cell).
  /// 
  /// Returns a list of 16 items: numbers 1-15 followed by null for the empty cell.
  List<int?> _generateGridNumbers() {
    final List<int?> numbers = [];
    for (int i = 1; i <= 15; i++) {
      numbers.add(i);
    }
    numbers.add(null); // Empty cell
    return numbers;
  }

  @override
  Widget build(BuildContext context) {
    final gridNumbers = _generateGridNumbers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grid of Numbers'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: AspectRatio(
            aspectRatio: 1.0,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 2.0,
                mainAxisSpacing: 2.0,
              ),
              itemCount: 16,
              itemBuilder: (BuildContext context, int index) {
                return NumberTile(number: gridNumbers[index]);
              },
            ),
          ),
        ),
      ),
    );
  }
}

