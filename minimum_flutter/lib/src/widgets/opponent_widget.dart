import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/models/player.dart';

class OpponentWidget extends StatelessWidget {
  const OpponentWidget({
    super.key,
    required this.player,
    required this.cardCount,
    required this.score,
    required this.isCurrentPlayer,
  });

  final Player player;
  final int cardCount;
  final int score;
  final bool isCurrentPlayer;

  @override
  Widget build(BuildContext context) {
    // A simple representation of a face-down card.
    final faceDownCard = Container(
      width: 40,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.blueGrey,
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Icon(Icons.style, color: Colors.white54),
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: isCurrentPlayer
            ? Border.all(color: Colors.yellowAccent, width: 3)
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            player.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              faceDownCard,
              const SizedBox(width: 8),
              Text(
                'x$cardCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Score: $score', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
