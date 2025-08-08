import 'package:flutter/material.dart';
// import 'package:minimum_flutter/src/dev/sample_data.dart';
import 'package:minimum_flutter/src/game_logic/computer_player.dart';
import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/game_logic/utils.dart';
import 'package:minimum_flutter/src/models/player.dart';
import 'package:minimum_flutter/src/services/game_service.dart';
import 'package:minimum_flutter/src/widgets/opponent_widget.dart';
import 'package:minimum_flutter/src/widgets/overlapping_player_hand.dart';
import 'package:minimum_flutter/src/widgets/table_area_widget.dart';
import 'package:minimum_flutter/src/models/card.dart' as game;
import 'package:minimum_flutter/src/widgets/round_end_dialog.dart';

enum TurnPhase { playing, picking }

enum GameMode { vsComputer, online }

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.gameMode,
    this.gameId,
    this.localPlayerName,
  }) : assert(gameMode == GameMode.online ? gameId != null : true);

  final GameMode gameMode;
  final String? gameId;
  final String? localPlayerName;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // --- Local UI State ---
  // This state is not shared and only affects the local user's UI.
  List<game.Card> _selectedCards = [];
  List<game.Card> _playedTurn = [];
  TurnPhase _turnPhase = TurnPhase.playing;
  bool _isComputerThinking = false;

  // --- Shared Game State (managed differently based on mode) ---
  GameState? _gameState;
  Stream<GameState>? _gameStateStream;
  final GameService _gameService = GameService();

  @override
  void initState() {
    super.initState();
    if (widget.gameMode == GameMode.vsComputer) {
      _gameState = GameState.newGame(
        id: widget.gameId!,
        players: [
          Player(id: 'p1', name: widget.localPlayerName!),
          const Player(id: 'p2', name: 'Computer'),
        ],
      ).startGame();

      _triggerComputerTurnCheck();
    } else {
      // For online mode, we listen to the stream.
      _gameStateStream = _gameService.streamGameState(widget.gameId!);
    }
  }

  // --- Computer Player Logic (only for vsComputer mode) ---
  void _triggerComputerTurnCheck() {
    if (widget.gameMode == GameMode.vsComputer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runComputerTurnIfNeeded();
      });
    }
  }

  Future<void> _runComputerTurnIfNeeded() async {
    final isComputerTurn =
        widget.gameMode == GameMode.vsComputer &&
        _gameState != null &&
        _gameState!.currentPlayerIndex != 0 &&
        _gameState!.phase == GamePhase.playing &&
        !_isComputerThinking;

    if (isComputerTurn) {
      setState(() => _isComputerThinking = true);
      await Future.delayed(const Duration(seconds: 1));

      final computerPlayerIndex = _gameState!.currentPlayerIndex;
      final move = ComputerPlayer.determineNextMove(
        _gameState!,
        computerPlayerIndex,
      );
      GameState newState;

      if (move.action == AIAction.show) {
        newState = _gameState!.declareShow(computerPlayerIndex).advanceTurn();
      } else {
        // AIAction.play
        // Visually show the computer "selecting" the card.
        setState(() => _selectedCards = move.cards);
        await Future.delayed(const Duration(milliseconds: 500));

        final turnToPlay = move.cards;
        if (toPickCard(turnToPlay, _gameState!.lastTurn)) {
          // If a pick is required, the computer plays, then picks from the deck.
          newState = _gameState!
              .playCards(computerPlayerIndex, turnToPlay)
              .pickNewCard(computerPlayerIndex)
              .copyWith(lastTurn: turnToPlay)
              .advanceTurn();
        } else {
          // If no pick is required, it's a simple play.
          newState = _gameState!
              .playCards(computerPlayerIndex, turnToPlay)
              .copyWith(lastTurn: turnToPlay)
              .advanceTurn();
        }
      }

      // Clear the visual selection and update the state. The update will trigger
      // the next turn check.
      setState(() {
        _selectedCards = [];
        _isComputerThinking = false;
      });
      await _updateState(newState);
    }
  }

  // --- Player Action Handlers ---
  Future<void> _updateState(GameState newState) async {
    if (widget.gameMode == GameMode.vsComputer) {
      setState(() {
        _gameState = newState;
      });
      _triggerComputerTurnCheck();
    } else {
      // In online mode, we just send the new state to Firebase.
      // The StreamBuilder will handle the UI update when it receives the new state.
      await _gameService.updateGame(widget.gameId!, newState);
    }
  }

  void _handleCardTapped(game.Card card) {
    setState(() {
      if (_selectedCards.contains(card)) {
        _selectedCards.remove(card);
      } else {
        _selectedCards.add(card);
      }
    });
  }

  Future<void> _handlePlay(
    GameState currentGameState,
    int localPlayerIndex,
  ) async {
    final turnToPlay = List<game.Card>.from(_selectedCards);

    // Check if the played turn requires the player to pick a card.
    // This check happens BEFORE any state is changed.
    if (toPickCard(turnToPlay, currentGameState.lastTurn)) {
      // The player must now pick. The turn does NOT advance.
      // We do NOT update the server yet. We only update the local UI.
      setState(() {
        _playedTurn = turnToPlay; // Store the played cards locally.
        _turnPhase = TurnPhase.picking;
        _selectedCards = [];
      });
    } else {
      // The turn is valid and complete.
      // Now we perform all state changes and send the final result.
      var newState = currentGameState.playCards(localPlayerIndex, turnToPlay);
      newState = newState.copyWith(
        lastTurn: turnToPlay,
      ); // The played cards are now the last turn.
      newState = newState.advanceTurn();
      setState(() => _selectedCards = []); // Clear local selection.
      await _updateState(newState);
    }
  }

  Future<void> _handlePickNewCard(
    GameState currentGameState,
    int localPlayerIndex,
  ) async {
    // A turn was played locally, now we complete the action.
    var newState = currentGameState.playCards(localPlayerIndex, _playedTurn);
    newState = newState.pickNewCard(localPlayerIndex);
    newState = newState.copyWith(lastTurn: _playedTurn);
    newState = newState.advanceTurn();

    // Reset the local UI state back to 'playing' mode.
    setState(() {
      _turnPhase = TurnPhase.playing;
      _playedTurn = [];
    });
    // Send the final, updated state to the server/local state manager.
    await _updateState(newState);
  }

  Future<void> _handlePickLastTurn(
    GameState currentGameState,
    int localPlayerIndex,
  ) async {
    final turnToPick = List<game.Card>.from(currentGameState.lastTurn);

    // A turn was played locally, now we complete the action.
    var newState = currentGameState.playCards(localPlayerIndex, _playedTurn);
    newState = newState.pickLastTurn(localPlayerIndex, turnToPick);
    newState = newState.copyWith(lastTurn: _playedTurn);
    newState = newState.advanceTurn();

    // Reset the local UI state back to 'playing' mode.
    setState(() {
      _turnPhase = TurnPhase.playing;
      _playedTurn = [];
    });
    // Send the final, updated state to the server/local state manager.
    await _updateState(newState);
  }

  Future<void> _handleShow(
    GameState currentGameState,
    int localPlayerIndex,
  ) async {
    if (!currentGameState.canShow) return; // Extra safety check

    // Reset the local UI state completely to avoid any lingering visual elements
    // from interfering with the round-end dialog.
    setState(() {
      _selectedCards = [];
      _playedTurn = [];
      _turnPhase = TurnPhase.playing;
    });

    final newState = currentGameState
        .declareShow(localPlayerIndex)
        .advanceTurn();
    await _updateState(newState);
  }

  Future<void> _handleToggleReadyForNextRound(
    GameState currentGameState,
  ) async {
    final localPlayer = currentGameState.players.firstWhere(
      (p) => p.name == widget.localPlayerName,
      orElse: () => throw Exception('Local player not found in game state'),
    );
    final newState = currentGameState.togglePlayerReady(localPlayer.id);
    await _updateState(newState);
  }

  Future<void> _handlePlayAgain(GameState currentGameState) async {
    await _updateState(currentGameState.playAgain());
  }

  Future<void> _startNextRound(GameState currentGameState) async {
    await _updateState(currentGameState.startNextRound());
  }

  void _handleExitGame() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _handleUndoPlay() {
    setState(() {
      _turnPhase = TurnPhase.playing;
      _playedTurn = [];
      _selectedCards = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.gameMode == GameMode.online) {
      return StreamBuilder<GameState>(
        stream: _gameStateStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Error: ${snapshot.error}')),
            );
          }
          if (!snapshot.hasData) {
            return const Scaffold(body: Center(child: Text('Game not found.')));
          }
          final gameState = snapshot.data!;
          return _buildGameUI(gameState);
        },
      );
    } else {
      // vsComputer mode uses the local _gameState
      return _buildGameUI(_gameState!);
    }
  }

  Widget _buildGameUI(GameState gameState) {
    final localPlayerIndex = gameState.players.indexWhere(
      (p) => p.name == widget.localPlayerName,
    );

    if (localPlayerIndex == -1) {
      // This can happen briefly in online mode before the player is added
      // or if something went wrong in vsComputer mode.
      return const Scaffold(body: Center(child: Text('Setting up game...')));
    }

    final isMyTurn = gameState.currentPlayerIndex == localPlayerIndex;

    // Create a list of opponents with their original indices to avoid lookup errors.
    final opponents = gameState.players
        .asMap()
        .entries
        .where(
          (entry) =>
              entry.key != localPlayerIndex &&
              entry.value.status == PlayerStatus.active,
        )
        .map((entry) => (index: entry.key, player: entry.value))
        .toList();
    return WillPopScope(
      onWillPop: _onLeaveGameAttempt,
      child: Scaffold(
        backgroundColor: Colors.green.shade900,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Minimum'),
              if (widget.gameMode == GameMode.online)
                Text(
                  'Game ID: ${widget.gameId}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Round ${gameState.roundNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (opponents.isNotEmpty)
              Positioned(
                top: 20,
                left: 20,
                child: OpponentWidget(
                  player: opponents[0].player,
                  score: gameState.totalScores[opponents[0].index],
                  cardCount: gameState
                      .playerCards[opponents[0].index.toString()]!
                      .length,
                  isCurrentPlayer:
                      gameState.currentPlayerIndex == opponents[0].index,
                ),
              ),
            if (opponents.length > 1)
              Positioned(
                top: 20,
                right: 20,
                child: OpponentWidget(
                  player: opponents[1].player,
                  score: gameState.totalScores[opponents[1].index],
                  cardCount: gameState
                      .playerCards[opponents[1].index.toString()]!
                      .length,
                  isCurrentPlayer:
                      gameState.currentPlayerIndex == opponents[1].index,
                ),
              ),
            Center(
              child: TableAreaWidget(
                marketCards: gameState.lastTurn,
                remainingCardCount: gameState.remainingCards.length,
              ),
            ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: OverlappingPlayerHand(
                cards: gameState.playerCards[localPlayerIndex.toString()]!,
                selectedCards: _selectedCards,
                isEnabled: isMyTurn && _turnPhase == TurnPhase.playing,
                onCardTapped: _handleCardTapped,
              ),
            ),
            if (isMyTurn && gameState.phase == GamePhase.playing)
              Positioned(
                bottom: 150,
                left: 0,
                right: 0,
                child: _buildActionButtons(gameState, localPlayerIndex),
              ),
            if (_turnPhase == TurnPhase.picking)
              Positioned(
                bottom: 205,
                left: 0,
                right: 0,
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: _playedTurn
                              .map(
                                (card) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4.0,
                                  ),
                                  child: Image.asset(
                                    'assets/cards/${card.drawableId}.png',
                                    height: 80,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _handleUndoPlay,
                        icon: const Icon(Icons.undo, size: 16),
                        label: const Text('Undo'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: Colors.white54),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (gameState.phase != GamePhase.playing)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: RoundEndDialog(
                    gameState: gameState,
                    gameMode: widget.gameMode,
                    localPlayerName: widget.localPlayerName!,
                    onNextRound: () => _startNextRound(gameState),
                    onToggleReady: () =>
                        _handleToggleReadyForNextRound(gameState),
                    onPlayAgain: () => _handlePlayAgain(gameState),
                    onExit: _handleExitGame,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<bool> _onLeaveGameAttempt() async {
    // If not in online mode, allow pop without confirmation.
    if (widget.gameMode != GameMode.online) {
      return true;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Game?'),
        content: const Text('Are you sure you want to leave the game?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (result == true) {
      if (widget.gameId != null) {
        // Fetch the latest state directly from the service to ensure we have it.
        final gameState = await _gameService.getGameState(widget.gameId!);
        if (gameState != null) {
          final localPlayer = gameState.players.firstWhere(
            (p) => p.name == widget.localPlayerName,
          );
          await _gameService.removePlayerFromGame(
            widget.gameId!,
            localPlayer.id,
          );
        }
      }
      return true; // Allow the pop to proceed.
    }

    return false; // Prevent the pop.
  }

  Widget _buildActionButtons(GameState gameState, int localPlayerIndex) {
    if (_turnPhase == TurnPhase.picking) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => _handlePickNewCard(gameState, localPlayerIndex),
            child: const Text('Pick from Deck'),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: gameState.lastTurn.isNotEmpty
                ? () => _handlePickLastTurn(gameState, localPlayerIndex)
                : null,
            child: const Text('Pick Last Turn'),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: isValidTurn(_selectedCards)
                ? () => _handlePlay(gameState, localPlayerIndex)
                : null,
            child: const Text('Play'),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: gameState.canShow
                ? () => _handleShow(gameState, localPlayerIndex)
                : null,
            child: const Text('Show'),
          ),
        ],
      );
    }
  }
}
