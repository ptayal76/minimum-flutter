import 'dart:math';

import 'package:collection/collection.dart';
import 'package:minimum_flutter/src/game_logic/constants.dart';
import 'package:minimum_flutter/src/models/card.dart';

/// Checks if a given list of cards constitutes a valid turn.
/// A turn is valid if it's a single card, a set of cards with the same number,
/// or a sequence of cards of the same suit.
bool isValidTurn(List<Card> turn) {
  if (turn.isEmpty) {
    return false;
  }
  if (turn.length == 1 || isSet(turn) || isSequence(turn)) {
    return true;
  }
  return false;
}

/// Checks if a list of cards forms a set (all cards have the same number, ignoring wildcards).
bool isSet(List<Card> turn) {
  final nonWildCards = turn.where((card) => card.number != specialCard);
  if (nonWildCards.isEmpty) {
    return true; // A turn of only wildcards is a valid set.
  }
  final firstCardNumber = nonWildCards.first.number;
  return nonWildCards.every((card) => card.number == firstCardNumber);
}

/// Checks if a list of cards forms a sequence (consecutive numbers of the same suit, allowing for wildcards).
bool isSequence(List<Card> turn) {
  if (turn.length < 3) {
    return false;
  }

  final nonWildCards = turn
      .where((card) => card.number != specialCard)
      .toList();
  if (nonWildCards.isEmpty) {
    return true; // A turn of only wildcards is a valid sequence if n >= 3
  }

  // Check if all non-wildcards are of the same suit.
  final firstSuit = nonWildCards.first.suit;
  if (!nonWildCards.every((card) => card.suit == firstSuit)) {
    return false;
  }

  // Sort by number to find gaps.
  nonWildCards.sort((a, b) => a.number.compareTo(b.number));

  int gaps = 0;
  for (int i = 0; i < nonWildCards.length - 1; i++) {
    gaps += nonWildCards[i + 1].number - nonWildCards[i].number - 1;
  }

  final wildCardCount = turn.length - nonWildCards.length;
  return gaps <= wildCardCount;
}

/// A utility function to determine if a player needs to pick a card after their turn.
/// This logic appears complex in the original and has been ported directly.
/// It seems to check if the played turn can "merge" with the previous turn.
bool toPickCard(List<Card> playerTurn, List<Card>? lastTurn) {
  if (lastTurn == null || lastTurn.isEmpty) {
    return true;
  }
  if (playerTurn.length == 1 || isSet(playerTurn)) {
    if (lastTurn.length == 1 || isSet(lastTurn)) {
      final combined = [...playerTurn, ...lastTurn];
      return !isSet(combined);
    } else {
      return true;
    }
  }
  if (isSequence(playerTurn)) {
    if (isSequence(lastTurn)) {
      return !areSequencesEquivalent(playerTurn, lastTurn);
    } else {
      return true;
    }
  }
  return true;
}

/// Checks if two sequences are equivalent, considering wildcards.
///
/// Two sequences are equivalent if there is at least one concrete sequence
/// (e.g., 4-5-6) that both hands could represent.
bool areSequencesEquivalent(List<Card> sequence1, List<Card> sequence2) {
  if (sequence1.length != sequence2.length) {
    return false;
  }

  // Ensure both are of the same suit.
  final s1Suit = sequence1
      .firstWhere((c) => c.number != specialCard, orElse: () => sequence1.first)
      .suit;
  final s2Suit = sequence2
      .firstWhere((c) => c.number != specialCard, orElse: () => sequence2.first)
      .suit;
  if (s1Suit != s2Suit) {
    return false;
  }

  final s1Numbers = sequence1
      .where((c) => c.number != specialCard)
      .map((c) => c.number)
      .toList();
  final s2Numbers = sequence2
      .where((c) => c.number != specialCard)
      .map((c) => c.number)
      .toList();

  final allPossible = _getAllSequencesOfSize(sequence1.length);
  final possibleForS1 = _getSequencesContainingSubsequence(
    allPossible,
    s1Numbers,
  );

  if (possibleForS1.isEmpty) {
    return false;
  }

  final possibleForBoth = _getSequencesContainingSubsequence(
    possibleForS1,
    s2Numbers,
  );

  return possibleForBoth.isNotEmpty;
}

/// Generates all possible numeric sequences of a given size.
/// For example, for size 3, it returns [[1,2,3], [2,3,4], ...].
List<List<int>> _getAllSequencesOfSize(int size) {
  if (size < 3 || size > 13) {
    return [];
  }
  final sequences = <List<int>>[];
  for (int i = 1; i <= 14 - size; i++) {
    sequences.add(List.generate(size, (j) => i + j));
  }
  return sequences;
}

/// Filters a list of sequences to find those that contain all numbers from a given subsequence.
List<List<int>> _getSequencesContainingSubsequence(
  List<List<int>> allSequences,
  List<int> subsequence,
) {
  if (subsequence.isEmpty) {
    return allSequences;
  }
  return allSequences.where((sequence) {
    return subsequence.every((number) => sequence.contains(number));
  }).toList();
}
