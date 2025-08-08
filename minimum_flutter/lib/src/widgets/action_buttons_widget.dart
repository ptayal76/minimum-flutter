import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/game_logic/utils.dart';
import 'package:minimum_flutter/src/models/card.dart' as game;

class ActionButtonsWidget extends StatelessWidget {
  const ActionButtonsWidget({
    super.key,
    required this.selectedCards,
    required this.onPlay,
    required this.onPick,
    required this.onShow,
  });

  final List<game.Card> selectedCards;
  final VoidCallback onPlay;
  final VoidCallback onPick;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final canPlay = isValidTurn(selectedCards);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton.icon(
          onPressed: canPlay ? onPlay : null,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Play'),
          style: ElevatedButton.styleFrom(
            backgroundColor: canPlay ? Colors.blueAccent : Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(onPressed: onPick, child: const Text('Pick')),
            const SizedBox(width: 8),
            TextButton(onPressed: onShow, child: const Text('Show')),
          ],
        ),
      ],
    );
  }
}
