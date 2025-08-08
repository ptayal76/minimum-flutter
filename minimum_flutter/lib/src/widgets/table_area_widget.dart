import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/models/card.dart' as game;

class TableAreaWidget extends StatelessWidget {
  const TableAreaWidget({
    super.key,
    required this.marketCards,
    required this.remainingCardCount,
  });

  final List<game.Card> marketCards;
  final int remainingCardCount;

  @override
  Widget build(BuildContext context) {
    // A simple representation of a face-down card for the draw pile.
    final drawPile = Container(
      width: 80,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.blueGrey,
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.style, color: Colors.white54, size: 40),
            const SizedBox(height: 8),
            Text(
              '$remainingCardCount',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        drawPile,
        const SizedBox(width: 20),
        // Display the last played turn
        SizedBox(
          height: 110,
          child: marketCards.isEmpty
              ? Container(
                  width: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Empty',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                )
              : Row(
                  children: marketCards
                      .map(
                        (card) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Image.asset(
                            'assets/cards/${card.drawableId}.png',
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
