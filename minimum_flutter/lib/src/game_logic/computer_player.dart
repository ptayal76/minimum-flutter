import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/models/card.dart';

class ComputerPlayer {
  /// Determines the computer's next move based on a simple strategy.
  ///
  /// Returns a `ComputerMove` object containing the card(s) to play
  /// and the action to take (play or show).
  static ComputerMove determineNextMove(GameState gameState, int playerIndex) {
    final hand = gameState.playerCards[playerIndex.toString()]!;

    // Strategy 1: If allowed and hand score is low, show.
    final handScore = hand.fold(0, (sum, card) => sum + card.value);
    if (gameState.canShow && handScore <= 5) {
      return ComputerMove(action: AIAction.show, cards: []);
    }

    // Strategy 2: Find the highest-value card that is not a special card (Jack/11)
    // and play it.
    Card? cardToPlay;
    int maxCardValue = -1;

    for (final card in hand) {
      if (card.number != 11 && card.number > maxCardValue) {
        maxCardValue = card.number;
        cardToPlay = card;
      }
    }

    // If all cards are special cards (or hand is empty), just play the first card.
    if (cardToPlay == null && hand.isNotEmpty) {
      cardToPlay = hand.first;
    }

    if (cardToPlay != null) {
      return ComputerMove(action: AIAction.play, cards: [cardToPlay]);
    }

    // Default to showing if allowed and no other move is possible.
    if (gameState.canShow) {
      return ComputerMove(action: AIAction.show, cards: []);
    }

    // This case should be rare: cannot show and has no cards to play.
    // We'll have to return an empty play, which should be handled gracefully.
    return ComputerMove(action: AIAction.play, cards: []);
  }
}

enum AIAction { play, show }

class ComputerMove {
  final AIAction action;
  final List<Card> cards;

  ComputerMove({required this.action, required this.cards});
}
