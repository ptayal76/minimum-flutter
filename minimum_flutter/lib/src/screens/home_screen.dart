import 'package:flutter/material.dart';
import 'package:minimum_flutter/src/screens/game_screen.dart';
import 'package:minimum_flutter/src/screens/lobby_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minimum Card Game')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GameScreen(
                      gameMode: GameMode.vsComputer,
                      gameId:
                          'local_game_${DateTime.now().millisecondsSinceEpoch}',
                      localPlayerName: 'You',
                    ),
                  ),
                );
              },
              child: const Text('Single Player (VS Comp)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const LobbyScreen()),
                );
              },
              child: const Text('Multiplayer (Online)'),
            ),
          ],
        ),
      ),
    );
  }
}
 