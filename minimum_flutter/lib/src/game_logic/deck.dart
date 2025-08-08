import 'dart:math';

import 'package:minimum_flutter/src/models/card.dart';
import 'package:minimum_flutter/src/models/suit.dart';

/// Represents a standard 52-card deck.
class Deck {
  Deck({int? seed}) : _random = Random(seed) {
    _cards = [];
    for (var suit in Suit.values) {
      for (var number = 1; number <= 13; number++) {
        _cards.add(Card(number: number, suit: suit));
      }
    }
  }

  final Random _random;
  late List<Card> _cards;

  List<Card> get cards => _cards;
  int get seed => _random.nextInt(1 << 32);

  void shuffle() {
    _cards.shuffle(_random);
  }

  /// Deals a specified number of cards from the top of the deck.
  List<Card> deal(int count) {
    final dealtCards = <Card>[];
    for (int i = 0; i < count; i++) {
      if (_cards.isNotEmpty) {
        dealtCards.add(_cards.removeAt(0));
      }
    }
    return dealtCards;
  }

  /// Returns the cards remaining in the deck after dealing.
  List<Card> getRemainingCards(int playerCount, int cardsPerPlayer) {
    final dealtCards = playerCount * cardsPerPlayer;
    return _cards.sublist(dealtCards);
  }
}
