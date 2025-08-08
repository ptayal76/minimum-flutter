import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/models/player.dart';
import 'package:minimum_flutter/src/screens/game_screen.dart';
import 'package:minimum_flutter/src/services/game_service.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final GameService _gameService = GameService();
  final TextEditingController _gameIdController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  String? _gameId;
  String? _localPlayerName;
  String? _localPlayerId;
  StreamSubscription? _gameStateSubscription;

  @override
  void dispose() {
    _gameStateSubscription?.cancel();
    super.dispose();
  }

  void _listenToGame(String gameId) {
    _gameStateSubscription = _gameService.streamGameState(gameId).listen((
      gameState,
    ) {
      if (gameState.phase == GamePhase.playing && mounted) {
        // Game has started, navigate to the game screen.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => GameScreen(
              gameMode: GameMode.online,
              gameId: gameId,
              localPlayerName: _localPlayerName,
            ),
          ),
        );
      }
    });
  }

  Future<void> _createGame() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter your name.')));
      return;
    }
    setState(() => _isLoading = true);

    final playerName = _nameController.text.trim();
    final newPlayer = Player(
      id: 'player_${DateTime.now().millisecondsSinceEpoch}',
      name: playerName,
    );

    try {
      final gameId = await _gameService.createGame(players: [newPlayer]);
      setState(() {
        _gameId = gameId;
        _localPlayerName = playerName;
        _localPlayerId = newPlayer.id;
      });
      _listenToGame(gameId);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error creating game: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _joinGame() async {
    final gameId = _gameIdController.text.trim();
    final playerName = _nameController.text.trim();
    if (gameId.isEmpty || playerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name and a Game ID.')),
      );
      return;
    }
    setState(() => _isLoading = true);

    final newPlayer = Player(
      id: 'player_${DateTime.now().millisecondsSinceEpoch}',
      name: playerName,
    );

    try {
      // First, add the player to the game. This function returns void.
      await _gameService.addPlayerToGame(gameId, newPlayer);

      // Then, fetch the updated game state to check its phase.
      final gameState = await _gameService.getGameState(gameId);

      if (gameState != null && gameState.phase == GamePhase.playing) {
        // Game has already started. Navigate directly to the game.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => GameScreen(
              gameMode: GameMode.online,
              gameId: gameId,
              localPlayerName: playerName,
            ),
          ),
        );
        return; // Stop further execution
      }

      // Game has not started, proceed to the waiting lobby.
      setState(() {
        _gameId = gameId;
        _localPlayerName = playerName;
        _localPlayerId = newPlayer.id;
      });
      _listenToGame(gameId);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error joining game: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleReady(GameState gameState) async {
    final newGameState = gameState.togglePlayerReady(_localPlayerId!);
    await _gameService.updateGame(gameState.id, newGameState);
  }

  Future<void> _startGame(GameState gameState) async {
    final newGameState = gameState.startGame();
    await _gameService.updateGame(gameState.id, newGameState);
  }

  Future<bool> _onLeaveLobbyAttempt() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Lobby?'),
        content: const Text('Are you sure you want to leave this lobby?'),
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
      if (_gameId != null && _localPlayerId != null) {
        final gameState = await _gameService.getGameState(_gameId!);
        if (gameState != null) {
          final isHost = gameState.players[0].id == _localPlayerId;
          if (isHost) {
            await _gameService.deleteGame(_gameId!);
          } else {
            await _gameService.removePlayerFromGame(_gameId!, _localPlayerId!);
          }
        }
      }
      return true; // Allow pop
    }
    return false; // Prevent pop
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minimum Lobby'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_gameId == null) {
              Navigator.of(context).pop();
              return;
            }
            _onLeaveLobbyAttempt().then((canPop) {
              if (canPop) {
                Navigator.of(context).pop();
              }
            });
          },
        ),
      ),
      body: WillPopScope(
        onWillPop: () async {
          if (_gameId == null) {
            return true;
          }
          return _onLeaveLobbyAttempt();
        },
        child: _gameId == null ? _buildInitialLobby() : _buildWaitingLobby(),
      ),
    );
  }

  Widget _buildInitialLobby() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Your Name',
              border: OutlineInputBorder(),
            ),
            enabled: !_isLoading,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _createGame,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create Game'),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          TextField(
            controller: _gameIdController,
            decoration: const InputDecoration(
              labelText: 'Enter Game ID to Join',
              border: OutlineInputBorder(),
            ),
            enabled: !_isLoading,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _isLoading ? null : _joinGame,
            child: const Text('Join Game'),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingLobby() {
    return StreamBuilder<GameState?>(
      stream: _gameService.streamGameState(_gameId!),
      builder: (context, snapshot) {
        // First, handle the loading state.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // After loading, if there's no data, it means the game was deleted.
        if (!snapshot.hasData || snapshot.data == null) {
          // If the game is deleted (e.g., host left), pop back.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context).popUntil((route) => route.isFirst);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('The host has left the lobby.')),
              );
            }
          });
          // Show a spinner while we are navigating away.
          return const Center(child: CircularProgressIndicator());
        }

        final gameState = snapshot.data!;
        final activePlayers = gameState.activePlayers;
        final localPlayerIsHost =
            activePlayers.isNotEmpty && activePlayers[0].id == _localPlayerId;
        final allPlayersReady =
            gameState.readyPlayerIds.length >=
            (activePlayers.length > 1 ? activePlayers.length - 1 : 0);

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Game ID',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SelectableText(
                            _gameId!,
                            style: const TextStyle(
                              fontSize: 24,
                              fontFamily: 'monospace',
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _gameId!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Game ID Copied!'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Players (${activePlayers.length})',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: activePlayers.length,
                  itemBuilder: (context, index) {
                    final player = activePlayers[index];
                    final isReady = gameState.readyPlayerIds.contains(
                      player.id,
                    );
                    final totalScore = gameState.totalScores.length > index
                        ? gameState.totalScores[index]
                        : 0;

                    return Card(
                      color: Colors.blueGrey.shade800,
                      child: ListTile(
                        leading: index == 0
                            ? const Icon(Icons.star, color: Colors.amber)
                            : isReady
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : const Icon(Icons.hourglass_empty),
                        title: Text(player.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Score: $totalScore',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(width: 16),
                            if (player.name == _localPlayerName)
                              const Text('(You)'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (localPlayerIsHost)
                ElevatedButton(
                  onPressed: activePlayers.length > 1 && allPlayersReady
                      ? () => _startGame(gameState)
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: activePlayers.length > 1 && allPlayersReady
                        ? Colors.green
                        : Colors.grey.shade700,
                  ),
                  child: Text(
                    activePlayers.length > 1 && allPlayersReady
                        ? 'Start Game'
                        : 'Waiting for players...',
                    style: const TextStyle(fontSize: 18),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: () => _toggleReady(gameState),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        gameState.readyPlayerIds.contains(_localPlayerId)
                        ? Colors.grey.shade700
                        : Colors.green,
                  ),
                  child: Text(
                    gameState.readyPlayerIds.contains(_localPlayerId)
                        ? 'Unready'
                        : 'Ready',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
