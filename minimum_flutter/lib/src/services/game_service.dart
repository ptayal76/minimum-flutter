import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/models/player.dart';

/// A service class to manage all interactions with the Firestore database
/// for multiplayer games.
class GameService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'games';

  /// Creates a new game document in Firestore.
  ///
  /// Takes a list of [Player] objects, generates a new [GameState],
  /// and saves it to Firestore.
  ///
  /// Returns the unique ID of the created game room.
  Future<String> createGame({required List<Player> players}) async {
    String gameId;
    DocumentSnapshot existingGame;

    do {
      gameId = (10000 + Random().nextInt(90000)).toString();
      existingGame = await _db.collection(_collectionPath).doc(gameId).get();
    } while (existingGame.exists);

    final newGame = GameState.newGame(id: gameId, players: players);
    await _db.collection(_collectionPath).doc(gameId).set(newGame.toJson());
    return gameId;
  }

  /// Updates the state of an existing game in Firestore.
  Future<void> updateGame(String gameId, GameState gameState) async {
    await _db.collection('games').doc(gameId).set(gameState.toJson());
  }

  Future<GameState?> getGameState(String gameId) async {
    final doc = await _db.collection('games').doc(gameId).get();
    if (doc.exists) {
      return GameState.fromJson(doc.data()!);
    }
    return null;
  }

  /// Provides a real-time stream of a game's state.
  ///
  /// The UI can listen to this stream to automatically rebuild
  /// whenever the game data changes in Firestore.
  Stream<GameState> streamGameState(String gameId) {
    return _db.collection(_collectionPath).doc(gameId).snapshots().map((
      snapshot,
    ) {
      if (snapshot.exists && snapshot.data() != null) {
        return GameState.fromJson(snapshot.data()!);
      } else {
        throw Exception('Game with ID $gameId does not exist.');
      }
    });
  }

  /// A method to add a new player to an existing game.
  /// This would be used in a lobby screen before the game starts.
  Future<void> addPlayerToGame(String gameId, Player newPlayer) async {
    final docRef = _db.collection(_collectionPath).doc(gameId);

    // Using a transaction to ensure atomic read-update.
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception("Game does not exist!");
      }

      final currentGame = GameState.fromJson(snapshot.data()!);

      // Prevent adding players if the game is already full or started in a real scenario.
      if (currentGame.phase != GamePhase.lobby) {
        throw Exception("Game has already started.");
      }

      final updatedPlayers = List<Player>.from(currentGame.players)
        ..add(newPlayer);

      final newGameState = currentGame.copyWith(players: updatedPlayers);

      transaction.set(docRef, newGameState.toJson());
    });
  }

  Future<void> removePlayerFromGame(String gameId, String playerId) async {
    final gameState = await getGameState(gameId);
    if (gameState != null) {
      final newState = gameState.removePlayer(playerId);
      await updateGame(gameId, newState);
    }
  }

  Future<void> deleteGame(String gameId) async {
    await _db.collection('games').doc(gameId).delete();
  }
}
