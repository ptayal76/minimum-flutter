import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minimum_flutter/src/models/card.dart';

enum TurnPhase { playing, picking }

class LocalUiState {
  final List<Card> selectedCards;
  final List<Card> playedTurn;
  final TurnPhase turnPhase;
  final bool isComputerThinking;

  LocalUiState({
    this.selectedCards = const [],
    this.playedTurn = const [],
    this.turnPhase = TurnPhase.playing,
    this.isComputerThinking = false,
  });

  LocalUiState copyWith({
    List<Card>? selectedCards,
    List<Card>? playedTurn,
    TurnPhase? turnPhase,
    bool? isComputerThinking,
  }) {
    return LocalUiState(
      selectedCards: selectedCards ?? this.selectedCards,
      playedTurn: playedTurn ?? this.playedTurn,
      turnPhase: turnPhase ?? this.turnPhase,
      isComputerThinking: isComputerThinking ?? this.isComputerThinking,
    );
  }
}

final localUiStateProvider =
    StateNotifierProvider<LocalUiStateNotifier, LocalUiState>(
      (ref) => LocalUiStateNotifier(),
    );

class LocalUiStateNotifier extends StateNotifier<LocalUiState> {
  LocalUiStateNotifier() : super(LocalUiState());

  void selectCard(Card card) {
    final selected = List<Card>.from(state.selectedCards);
    if (selected.contains(card)) {
      selected.remove(card);
    } else {
      selected.add(card);
    }
    state = state.copyWith(selectedCards: selected);
  }

  void setPlayedTurn(List<Card> cards) {
    state = state.copyWith(
      playedTurn: cards,
      turnPhase: TurnPhase.picking,
      selectedCards: [],
    );
  }

  void resetTurn() {
    state = state.copyWith(
      turnPhase: TurnPhase.playing,
      playedTurn: [],
      selectedCards: [],
    );
  }

  void setComputerThinking(bool value) {
    state = state.copyWith(isComputerThinking: value);
  }
}
