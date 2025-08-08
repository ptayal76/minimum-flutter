import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:minimum_flutter/src/game_logic/deck.dart';
import 'package:minimum_flutter/src/game_logic/utils.dart';
import 'package:minimum_flutter/src/models/card.dart';
import 'package:minimum_flutter/src/models/player.dart';

import 'constants.dart';

enum GamePhase { lobby, playing, roundEnded, gameOver }

/// Represents the entire state of a game, including players, scores, and round details.
/// This class will be serialized to and from Firestore.
@immutable
class GameState {
  const GameState({
    required this.id,
    required this.players,
    required this.playerCards,
    required this.remainingCards,
    required this.discardPile,
    required this.lastTurn,
    required this.deckSeed,
    required this.currentPlayerIndex,
    required this.roundScores,
    required this.roundNumber,
    required this.turnInRound,
    required this.phase,
    required this.readyPlayerIds,
    this.isGameOver = false,
  });

  final String id;
  final List<Player> players;
  final Map<String, List<Card>> playerCards; // PlayerIndex -> Cards
  final List<Card> remainingCards;
  final List<Card> discardPile;
  final List<Card> lastTurn;
  final int deckSeed;
  final int currentPlayerIndex;
  final Map<String, List<int>> roundScores; // PlayerIndex -> Round Scores
  final int roundNumber;
  final int turnInRound;
  final GamePhase phase;
  final List<String> readyPlayerIds;
  final bool isGameOver;

  /// A player can only show if every player has had at least one turn.
  bool get canShow => turnInRound >= players.length;

  /// Returns a list of all players who are still active in the game.
  List<Player> get activePlayers =>
      players.where((p) => p.status == PlayerStatus.active).toList();

  List<int> get totalScores {
    final scores = <int>[];
    for (int i = 0; i < players.length; i++) {
      final playerScores = roundScores[i.toString()] ?? [];
      scores.add(playerScores.fold(0, (a, b) => a + b));
    }
    return scores;
  }

  /// Creates a new game with a list of players.
  factory GameState.newGame({
    required String id,
    required List<Player> players,
    int cardsPerPlayer = 5,
  }) {
    final roundScores = {
      for (var i = 0; i < players.length; i++) i.toString(): <int>[],
    };

    return GameState(
      id: id,
      players: players,
      roundScores: roundScores,
      playerCards: const {}, // No cards dealt in the lobby
      remainingCards: [],
      discardPile: [],
      lastTurn: [],
      deckSeed: Random().nextInt(1 << 32),
      currentPlayerIndex: 0,
      roundNumber: 1,
      turnInRound: 0,
      phase: GamePhase.lobby, // Start in the lobby
      readyPlayerIds: [],
      isGameOver: false,
    );
  }

  /// Handles a player's action to play a set of cards.
  GameState playCards(int playerIndex, List<Card> turn) {
    final newPlayerCards = Map<String, List<Card>>.from(playerCards);
    final hand = List<Card>.from(newPlayerCards[playerIndex.toString()]!)
      ..removeWhere((card) => turn.contains(card));
    newPlayerCards[playerIndex.toString()] = hand;

    final newDiscardPile = List<Card>.from(discardPile)..addAll(lastTurn);

    return copyWith(playerCards: newPlayerCards, discardPile: newDiscardPile);
  }

  /// Handles a player's action to pick a new card from the deck.
  GameState pickNewCard(int playerIndex) {
    var currentDeck = List<Card>.from(remainingCards);
    var currentDiscard = List<Card>.from(discardPile);

    // If deck is empty, shuffle discard pile into it.
    if (currentDeck.isEmpty && currentDiscard.isNotEmpty) {
      currentDeck = List<Card>.from(currentDiscard);
      currentDeck.shuffle(
        Random(deckSeed),
      ); // Use the game's seed for consistency
      currentDiscard = [];
    }

    // If deck is STILL empty, something is wrong, but we prevent a crash.
    if (currentDeck.isEmpty) {
      return this; // Or throw an exception
    }

    final newPlayerCards = Map<String, List<Card>>.from(playerCards);
    final hand = List<Card>.from(newPlayerCards[playerIndex.toString()]!);

    hand.add(currentDeck.removeAt(0));
    newPlayerCards[playerIndex.toString()] = hand;

    return copyWith(
      remainingCards: currentDeck,
      discardPile: currentDiscard,
      playerCards: newPlayerCards,
    );
  }

  /// Handles a player's action to pick up the entire last played turn.
  GameState pickLastTurn(int playerIndex, List<Card> turnToPick) {
    final newPlayerCards = Map<String, List<Card>>.from(playerCards);
    final hand = List<Card>.from(newPlayerCards[playerIndex.toString()]!)
      ..addAll(turnToPick);
    newPlayerCards[playerIndex.toString()] = hand;

    return copyWith(playerCards: newPlayerCards, lastTurn: []);
  }

  /// Calculates scores at the end of a round when a player "shows".
  GameState declareShow(int declaringPlayerIndex) {
    // 1. Calculate the hand score for every player for this round.
    final currentRoundHandScores = List<int>.generate(
      players.length,
      (i) => _calculateHandScore(playerCards[i.toString()]!),
    );
    final declarerScore = currentRoundHandScores[declaringPlayerIndex];

    // 2. Determine if the declarer has the strictly lowest score.
    bool declarerIsLowest = true;
    for (int i = 0; i < players.length; i++) {
      if (i == declaringPlayerIndex) continue; // Don't compare to self
      if (currentRoundHandScores[i] <= declarerScore) {
        declarerIsLowest = false;
        break;
      }
    }

    // 3. Calculate final scores for this round based on the specified rules.
    final finalRoundScores = List<int>.from(currentRoundHandScores);
    if (declarerIsLowest) {
      // Shower has the minimum score, gets 0. Others keep their score.
      finalRoundScores[declaringPlayerIndex] = 0;
    } else {
      // Shower is punished with a 50 point penalty.
      finalRoundScores[declaringPlayerIndex] = 50;
      // Opponents with a score <= the shower's original score get 0.
      for (int i = 0; i < players.length; i++) {
        if (i == declaringPlayerIndex) continue;
        if (currentRoundHandScores[i] <= declarerScore) {
          finalRoundScores[i] = 0;
        }
      }
    }

    // 4. Update the all-time roundScores list.
    final newRoundScores = Map<String, List<int>>.from(
      roundScores.map((key, value) => MapEntry(key, List<int>.from(value))),
    );

    for (int i = 0; i < players.length; i++) {
      newRoundScores[i.toString()]!.add(finalRoundScores[i]);
    }

    // 5. Check for game over condition.
    final totals = newRoundScores.values
        .map((scores) => scores.fold(0, (a, b) => a + b))
        .toList();
    final bool isGameOver = totals.any((score) => score >= 100);

    return copyWith(
      phase: isGameOver ? GamePhase.gameOver : GamePhase.roundEnded,
      roundScores: newRoundScores,
      isGameOver: isGameOver,
      readyPlayerIds: [], // Reset ready players for the next round/game
    );
  }

  int _calculateHandScore(List<Card> hand) {
    return hand.fold(0, (sum, card) => sum + card.value);
  }

  /// Manually advances the turn to the next player.
  GameState advanceTurn() {
    if (activePlayers.isEmpty) {
      return this; // No active players left to advance to.
    }
    var newIndex = currentPlayerIndex;
    do {
      newIndex = (newIndex + 1) % players.length;
    } while (players[newIndex].status == PlayerStatus.left);

    return copyWith(currentPlayerIndex: newIndex, turnInRound: turnInRound + 1);
  }

  /// Sets a player's status to 'left'.
  GameState removePlayer(String playerId) {
    // This is complex because all our data is based on the player's index.
    // Changing the list of players would invalidate all lookups.
    // Instead of removing, we'll mark the player as "left".
    final newPlayers = List<Player>.from(players);
    final playerIndex = newPlayers.indexWhere((p) => p.id == playerId);

    if (playerIndex == -1) return this; // Player not found

    final playerToUpdate = newPlayers[playerIndex];
    newPlayers[playerIndex] = playerToUpdate.copyWith(
      status: PlayerStatus.left,
    );

    // Also remove them from the ready list.
    final newReadyPlayerIds = List<String>.from(readyPlayerIds)
      ..remove(playerId);

    var newState = copyWith(
      players: newPlayers,
      readyPlayerIds: newReadyPlayerIds,
    );

    // If the player who left was the current player, advance the turn.
    if (newState.currentPlayerIndex == playerIndex) {
      newState = newState.advanceTurn();
    }

    // If only one or zero players are left active, the game is over.
    if (newState.activePlayers.length <= 1 &&
        (phase == GamePhase.playing || phase == GamePhase.roundEnded)) {
      newState = newState.copyWith(phase: GamePhase.gameOver);
    }

    return newState;
  }

  /// Creates a copy of the game state with updated values.
  GameState copyWith({
    String? id,
    List<Player>? players,
    Map<String, List<Card>>? playerCards,
    List<Card>? remainingCards,
    List<Card>? discardPile,
    List<Card>? lastTurn,
    int? deckSeed,
    int? currentPlayerIndex,
    Map<String, List<int>>? roundScores,
    int? roundNumber,
    int? turnInRound,
    GamePhase? phase,
    List<String>? readyPlayerIds,
    bool? isGameOver,
  }) {
    final finalPlayers = players ?? this.players;
    Map<String, List<int>> finalRoundScores;

    if (roundScores != null) {
      // If roundScores are explicitly passed, use them.
      finalRoundScores = roundScores;
    } else if (players != null && players.length != this.players.length) {
      // If the player list is being replaced with one of a different size,
      // we must re-initialize the scores map to match. This handles players
      // joining in the lobby.
      finalRoundScores = {
        for (var i = 0; i < players.length; i++) i.toString(): <int>[],
      };
    } else {
      // Otherwise, keep the existing scores.
      finalRoundScores = this.roundScores;
    }

    return GameState(
      id: id ?? this.id,
      players: finalPlayers,
      playerCards: playerCards ?? this.playerCards,
      remainingCards: remainingCards ?? this.remainingCards,
      discardPile: discardPile ?? this.discardPile,
      lastTurn: lastTurn ?? this.lastTurn,
      deckSeed: deckSeed ?? this.deckSeed,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      roundScores: finalRoundScores,
      roundNumber: roundNumber ?? this.roundNumber,
      turnInRound: turnInRound ?? this.turnInRound,
      phase: phase ?? this.phase,
      readyPlayerIds: readyPlayerIds ?? this.readyPlayerIds,
      isGameOver: isGameOver ?? this.isGameOver,
    );
  }

  /// Creates a [GameState] instance from a JSON map.
  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      id: json['id'],
      players: (json['players'] as List)
          .map((p) => Player.fromJson(p))
          .toList(),
      playerCards: (json['playerCards'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          (value as List)
              .map((c) => Card.fromJson(c as Map<String, dynamic>))
              .toList(),
        ),
      ),
      remainingCards: (json['remainingCards'] as List)
          .map((c) => Card.fromJson(c))
          .toList(),
      discardPile: ((json['discardPile'] ?? []) as List)
          .map((c) => Card.fromJson(c))
          .toList(),
      lastTurn: (json['lastTurn'] as List)
          .map((c) => Card.fromJson(c))
          .toList(),
      deckSeed: json['deckSeed'] as int,
      currentPlayerIndex: json['currentPlayerIndex'] as int,
      roundScores: (json['roundScores'] as Map<String, dynamic>).map(
        (key, value) =>
            MapEntry(key, (value as List).map((s) => s as int).toList()),
      ),
      roundNumber: json['roundNumber'] as int,
      turnInRound: json['turnInRound'] as int? ?? 0,
      phase: GamePhase.values[json['phase'] as int],
      readyPlayerIds: List<String>.from(json['readyPlayers']),
      isGameOver: json['isGameOver'] as bool,
    );
  }

  /// Converts the [GameState] instance to a JSON map for Firestore.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'players': players.map((p) => p.toJson()).toList(),
      'playerCards': playerCards.map(
        (key, value) => MapEntry(key, value.map((c) => c.toJson()).toList()),
      ),
      'remainingCards': remainingCards.map((c) => c.toJson()).toList(),
      'discardPile': discardPile.map((c) => c.toJson()).toList(),
      'lastTurn': lastTurn.map((c) => c.toJson()).toList(),
      'deckSeed': deckSeed,
      'currentPlayerIndex': currentPlayerIndex,
      'roundScores': roundScores,
      'roundNumber': roundNumber,
      'turnInRound': turnInRound,
      'phase': phase.index,
      'readyPlayers': readyPlayerIds,
      'isGameOver': isGameOver,
    };
  }

  GameState togglePlayerReady(String playerId) {
    final newReadyPlayerIds = List<String>.from(readyPlayerIds);
    if (newReadyPlayerIds.contains(playerId)) {
      newReadyPlayerIds.remove(playerId);
    } else {
      newReadyPlayerIds.add(playerId);
    }
    return copyWith(readyPlayerIds: newReadyPlayerIds);
  }

  GameState playerReady(String playerId) {
    final newReadyPlayerIds = List<String>.from(readyPlayerIds)..add(playerId);
    // The game no longer auto-starts here. The host will trigger the next round.
    return copyWith(readyPlayerIds: newReadyPlayerIds);
  }

  GameState startNextRound() {
    final newDeck = Deck()..shuffle();
    final newPlayerCards = {
      for (var i = 0; i < players.length; i++) i.toString(): newDeck.deal(5),
    };
    return copyWith(
      roundNumber: roundNumber + 1,
      phase: GamePhase.playing,
      playerCards: newPlayerCards,
      remainingCards: newDeck.cards,
      discardPile: [],
      lastTurn: [],
      currentPlayerIndex: (roundNumber) % players.length, // Next dealer
      turnInRound: 0,
      readyPlayerIds: [],
    );
  }

  GameState startGame() {
    final deck = Deck(seed: deckSeed)..shuffle();
    final newPlayerCards = {
      for (var i = 0; i < players.length; i++) i.toString(): deck.deal(5),
    };
    return copyWith(
      phase: GamePhase.playing,
      playerCards: newPlayerCards,
      remainingCards: deck.cards,
    );
  }

  GameState playAgain() {
    // Resets the game to Round 1 with the same players, but shuffles the deck.
    return GameState.newGame(id: id, players: players).startGame();
  }
}
