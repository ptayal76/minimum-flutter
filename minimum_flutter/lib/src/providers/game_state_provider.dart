import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minimum_flutter/src/game_logic/game_state.dart';
import 'package:minimum_flutter/src/services/game_service.dart';
import 'package:minimum_flutter/src/models/player.dart';
import 'package:minimum_flutter/src/screens/game_screen.dart';
import 'game_service_provider.dart';

final gameStateProvider =
    StateNotifierProvider.family<
      GameStateNotifier,
      AsyncValue<GameState>,
      GameScreenArgs
    >((ref, args) => GameStateNotifier(ref, args));

class GameScreenArgs {
  final GameMode gameMode;
  final String? gameId;
  final String? localPlayerName;
  GameScreenArgs({required this.gameMode, this.gameId, this.localPlayerName});
}

class GameStateNotifier extends StateNotifier<AsyncValue<GameState>> {
  final Ref ref;
  final GameScreenArgs args;
  Stream<GameState>? _stream;
  GameState? _localState;

  GameStateNotifier(this.ref, this.args) : super(const AsyncValue.loading()) {
    if (args.gameMode == GameMode.vsComputer) {
      _localState = GameState.newGame(
        id: args.gameId!,
        players: [
          Player(id: 'p1', name: args.localPlayerName!),
          const Player(id: 'p2', name: 'Computer'),
        ],
      ).startGame();
      state = AsyncValue.data(_localState!);
    } else {
      _stream = ref.read(gameServiceProvider).streamGameState(args.gameId!);
      _stream!.listen(
        (gameState) {
          state = AsyncValue.data(gameState);
        },
        onError: (e, st) {
          state = AsyncValue.error(e, st);
        },
      );
    }
  }

  // For single player, update local state
  void updateLocal(GameState newState) {
    if (args.gameMode == GameMode.vsComputer) {
      _localState = newState;
      state = AsyncValue.data(newState);
    }
  }

  // For online, update Firestore
  Future<void> updateOnline(GameState newState) async {
    if (args.gameMode == GameMode.online && args.gameId != null) {
      await ref.read(gameServiceProvider).updateGame(args.gameId!, newState);
    }
  }
}
