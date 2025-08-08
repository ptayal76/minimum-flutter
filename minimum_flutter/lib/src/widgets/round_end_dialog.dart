import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/screens/game_screen.dart';

class RoundEndDialog extends StatelessWidget {
  const RoundEndDialog({
    super.key,
    required this.gameState,
    required this.gameMode,
    required this.localPlayerName,
    required this.onNextRound,
    required this.onPlayAgain,
    required this.onExit,
    this.onToggleReady,
  });

  final GameState gameState;
  final GameMode gameMode;
  final String localPlayerName;
  final VoidCallback onNextRound;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;
  final VoidCallback? onToggleReady;

  @override
  Widget build(BuildContext context) {
    final bool isGameOver = gameState.phase == GamePhase.gameOver;
    final winnerText = _getWinnerText();

    final localPlayer = gameState.players.firstWhere(
      (p) => p.name == localPlayerName,
      orElse: () =>
          throw Exception('Could not find local player in game state.'),
    );

    final bool isLocalPlayerReady = gameState.readyPlayerIds.contains(
      localPlayer.id,
    );

    // Host is always player 0.
    final bool isHost = localPlayer.id == gameState.players[0].id;

    // In online mode, the number of players who need to ready up is everyone except the host.
    final int requiredReadyCount = gameMode == GameMode.online
        ? gameState.players.length - 1
        : 0;
    final bool allPlayersReady =
        gameState.readyPlayerIds.length >= requiredReadyCount;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.blueGrey.shade800,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isGameOver ? 'Game Over' : 'Round ${gameState.roundNumber} Ended',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
            if (isGameOver && winnerText != null) ...[
              const SizedBox(height: 8),
              Text(
                winnerText,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: Colors.amber),
              ),
            ],
            const SizedBox(height: 16),
            _buildScoreTable(context),
            if (!isGameOver) ...[
              const SizedBox(height: 24),
              // --- "Next Round" / "Ready" Button ---
              if (gameMode == GameMode.online) ...[
                // For online, everyone must ready up. Host sees "Start" button.
                if (isHost)
                  ElevatedButton(
                    onPressed: allPlayersReady ? onNextRound : null,
                    child: Text(
                      allPlayersReady
                          ? 'Start Next Round'
                          : 'Waiting for players... (${gameState.readyPlayerIds.length}/$requiredReadyCount)',
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: onToggleReady,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLocalPlayerReady
                          ? Colors.grey.shade700
                          : Colors.green,
                    ),
                    child: Text(isLocalPlayerReady ? 'Unready' : 'Ready'),
                  ),
              ] else ...[
                // For vsComputer, it's just one button.
                ElevatedButton(
                  onPressed: onNextRound,
                  child: const Text('Next Round'),
                ),
              ],
            ] else ...[
              // --- "Play Again" / "Exit" Buttons for Game Over ---
              const SizedBox(height: 24),
              if (gameMode == GameMode.online && !isHost) ...[
                const OutlinedButton(
                  onPressed: null,
                  child: Text('Waiting for Host to Play Again...'),
                ),
              ] else ...[
                ElevatedButton(
                  onPressed: onPlayAgain,
                  child: const Text('Play Again'),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(onPressed: onExit, child: const Text('Exit to Menu')),
            ],
          ],
        ),
      ),
    );
  }

  String? _getWinnerText() {
    if (gameState.phase != GamePhase.gameOver) return null;

    int minScore = -1;
    int winnerIndex = -1;

    final totalScores = gameState.totalScores;

    for (int i = 0; i < totalScores.length; i++) {
      if (winnerIndex == -1 || totalScores[i] < minScore) {
        minScore = totalScores[i];
        winnerIndex = i;
      }
    }
    return '${gameState.players[winnerIndex].name} wins!';
  }

  Widget _buildScoreTable(BuildContext context) {
    final totalScores = gameState.totalScores;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildScoreRow(
          'Player',
          List.generate(
            gameState.roundNumber,
            (i) => i + 1,
          ).cast<int>(), // Header row with round numbers
          'Total',
          context,
          isHeader: true,
        ),
        const Divider(color: Colors.white54),
        ...List.generate(gameState.players.length, (playerIndex) {
          final player = gameState.players[playerIndex];
          final scores = gameState.roundScores[playerIndex.toString()] ?? [];
          final isReady = gameState.readyPlayerIds.contains(player.id);

          // We create a widget for the player name to include the ready status
          final playerNameWidget = Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(player.name),
                  if (playerIndex == 0)
                    const Text(
                      ' (Host)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white54,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
              if (gameMode == GameMode.online &&
                  gameState.phase == GamePhase.roundEnded &&
                  isReady)
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
            ],
          );

          return _buildScoreRow(
            playerNameWidget,
            scores,
            totalScores[playerIndex],
            context,
          );
        }),
      ],
    );
  }

  Widget _buildScoreRow(
    dynamic playerName, // Can be String or Widget
    List<int> scores,
    dynamic total, // Can be int or String
    BuildContext context, {
    bool isHeader = false,
  }) {
    final style = isHeader
        ? Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          )
        : Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: playerName is Widget
                ? playerName
                : Text(playerName.toString(), style: style),
          ),
          ...scores.map(
            (score) => Expanded(
              flex: 1,
              child: Text(
                score.toString(),
                textAlign: TextAlign.center,
                style: style?.copyWith(
                  color: score == 50
                      ? Colors.red.shade300
                      : score == 0
                      ? Colors.green.shade300
                      : Colors.white,
                  fontWeight: score == 50 || score == 0
                      ? FontWeight.bold
                      : null,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              total.toString(),
              textAlign: TextAlign.right,
              style: style?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
