import 'package:flutter/foundation.dart';

enum PlayerStatus { active, left }

/// Represents a player in the game.
@immutable
class Player {
  const Player({
    required this.id,
    required this.name,
    this.status = PlayerStatus.active,
  });

  /// The player's ID.
  final String id;

  /// The player's name.
  final String name;

  /// The player's current status.
  final PlayerStatus status;

  /// Creates a [Player] instance from a JSON map.
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      status: PlayerStatus.values[json['status'] ?? 0],
    );
  }

  /// Converts the [Player] instance to a JSON map for Firestore.
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'status': status.index};
  }

  /// Creates a copy of the player with updated values.
  Player copyWith({String? id, String? name, PlayerStatus? status}) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, name, status);

  @override
  String toString() {
    return 'Player{id: $id, name: $name, status: $status}';
  }
}
