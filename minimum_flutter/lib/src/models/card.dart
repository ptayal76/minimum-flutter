import 'package:flutter/foundation.dart';
import 'package:minimum_flutter/src/models/suit.dart';

/// Represents a single playing card with a number and a suit.
@immutable
class Card implements Comparable<Card> {
  const Card({required this.number, required this.suit});

  /// The numeric value of the card (e.g., 1 for Ace, 11 for Jack).
  final int number;

  /// The suit of the card.
  final Suit suit;

  /// The point value of the card in the game. Jack is 0.
  int get value => number == 11 ? 0 : number;

  /// A unique identifier for the card's image asset, e.g., "h_1" for Ace of Spades (Hukum).
  String get drawableId => '${suit.shortNotation.toLowerCase()}_$number';

  /// Creates a [Card] instance from a JSON map.
  /// This is used for deserializing data from Firestore.
  factory Card.fromJson(Map<String, dynamic> json) {
    return Card(
      number: json['number'] as int,
      suit: Suit.values.byName(json['suit'] as String),
    );
  }

  /// Converts the [Card] instance to a JSON map.
  /// This is used for serializing data to be stored in Firestore.
  Map<String, dynamic> toJson() {
    return {'number': number, 'suit': suit.name};
  }

  @override
  int compareTo(Card other) {
    return number.compareTo(other.number);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Card &&
          runtimeType == other.runtimeType &&
          number == other.number &&
          suit == other.suit;

  @override
  int get hashCode => Object.hash(number, suit);

  @override
  String toString() {
    return 'Card{number: $number, suit: $suit}';
  }
}
