import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/models/card.dart' as game;

class OverlappingPlayerHand extends StatelessWidget {
  const OverlappingPlayerHand({
    super.key,
    required this.cards,
    required this.selectedCards,
    required this.onCardTapped,
    this.isEnabled = true,
  });

  final List<game.Card> cards;
  final List<game.Card> selectedCards;
  final ValueChanged<game.Card> onCardTapped;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const SizedBox(height: 140);
    }

    const cardWidth = 90.0;
    const overlapAmount =
        40.0; // The amount each card overlaps the previous one

    return SizedBox(
      height: 140,
      width: (cards.length * (cardWidth - overlapAmount)) + overlapAmount,
      child: Stack(
        children: List.generate(cards.length, (index) {
          final card = cards[index];
          final isSelected = selectedCards.contains(card);
          return Positioned(
            left: index * (cardWidth - overlapAmount),
            bottom: isSelected ? 20 : 0,
            child: GestureDetector(
              onTap: () {
                if (isEnabled) {
                  onCardTapped(card);
                }
              },
              child: Image.asset(
                'assets/cards/${card.drawableId}.png',
                width: cardWidth,
                height: 120,
              ),
            ),
          );
        }),
      ),
    );
  }
}
