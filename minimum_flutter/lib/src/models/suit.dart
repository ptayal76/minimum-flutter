/// Represents the four suits in a standard deck of cards.
enum Suit { paan, chidi, eent, hukum }

/// An extension to provide additional properties to the [Suit] enum,
/// mirroring the functionality of the original Java enum.
extension SuitExtension on Suit {
  /// The full name of the suit (e.g., "Paan").
  String get fullName {
    switch (this) {
      case Suit.paan:
        return 'Paan';
      case Suit.chidi:
        return 'Chidi';
      case Suit.eent:
        return 'Eent';
      case Suit.hukum:
        return 'Hukum';
    }
  }

  /// The short, single-character representation of the suit (e.g., "P").
  String get shortNotation {
    switch (this) {
      case Suit.paan:
        return 'P';
      case Suit.chidi:
        return 'C';
      case Suit.eent:
        return 'E';
      case Suit.hukum:
        return 'H';
    }
  }
}
