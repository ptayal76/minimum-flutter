import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minimum_flutter/src/services/game_service.dart';

final gameServiceProvider = Provider<GameService>((ref) => GameService());
