import '../../../core/game_logic/models/formation.dart';
import '../../../core/game_logic/models/move.dart';
import '../../../core/game_logic/models/piece.dart';
import '../../../core/game_logic/models/power_field.dart';


/// Events exchanged between players over the transport layer.
sealed class GameEvent {
  const GameEvent();

  Map<String, dynamic> toJson();

  static GameEvent fromJson(Map<String, dynamic> json) {
    switch (json['type'] as String) {
      case 'formation_locked':
        return FormationLockedEvent(
          color: PlayerColor.values.byName(json['color'] as String),
          formation: Formation.fromJson(json['formation'] as Map<String, dynamic>),
        );
      case 'move_made':
        return MoveMadeEvent(
          move: Move.fromJson(json['move'] as Map<String, dynamic>),
        );
      case 'game_started':
        return GameStartedEvent(
          powerFields: (json['powerFields'] as List?)
              ?.map((f) => PowerField.fromJson(f as Map<String, dynamic>))
              .toList(),
        );
      case 'game_over':
        return GameOverEvent(
          winner: PlayerColor.values.byName(json['winner'] as String),
          reason: json['reason'] as String,
        );
      case 'player_joined':
        return PlayerJoinedEvent(
          color: PlayerColor.values.byName(json['color'] as String),
          displayName: json['displayName'] as String,
        );
      case 'player_left':
        return PlayerLeftEvent(
          color: PlayerColor.values.byName(json['color'] as String),
        );
      case 'shield_activated':
        return ShieldActivatedEvent(
          color: PlayerColor.values.byName(json['color'] as String),
        );
      case 'ship_moved':
        return ShipMovedEvent(
          color: PlayerColor.values.byName(json['color'] as String),
          xFraction: (json['xFraction'] as num).toDouble(),
          altitude: (json['altitude'] as num?)?.toDouble() ?? 0.5,
        );
      case 'maneuver_started':
        return ManeuverStartedEvent(
          color: PlayerColor.values.byName(json['color'] as String),
          maneuverId: json['maneuverId'] as String,
          level: (json['level'] as num?)?.toInt() ?? 1,
          mirrored: json['mirrored'] as bool? ?? false,
          originX: (json['originX'] as num?)?.toDouble() ?? 0.5,
          originAltitude: (json['originAltitude'] as num?)?.toDouble() ?? 0.5,
          enemyX: (json['enemyX'] as num?)?.toDouble() ?? 0.5,
          enemyAltitude: (json['enemyAltitude'] as num?)?.toDouble() ?? 0.5,
        );
      case 'battle_resolved':
        // A message from before mutual destruction has no flag: a win.
        return BattleResolvedEvent(
          winner: PlayerColor.values.byName(json['winner'] as String),
          mutualDestruction: json['mutualDestruction'] as bool? ?? false,
        );
      default:
        throw ArgumentError('Unknown event type: ${json['type']}');
    }
  }
}

class FormationLockedEvent extends GameEvent {
  final PlayerColor color;
  final Formation formation;

  const FormationLockedEvent({required this.color, required this.formation});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'formation_locked',
        'color': color.name,
        'formation': formation.toJson(),
      };
}

class MoveMadeEvent extends GameEvent {
  final Move move;

  const MoveMadeEvent({required this.move});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'move_made',
        'move': move.toJson(),
      };
}

class GameStartedEvent extends GameEvent {
  /// The host's power fields, for a guest that could not draw the same ones
  /// itself. Null when both sides know them, and from older apps; older apps
  /// ignore them.
  final List<PowerField>? powerFields;

  const GameStartedEvent({this.powerFields});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'game_started',
        if (powerFields != null)
          'powerFields': [for (final f in powerFields!) f.toJson()],
      };
}

class GameOverEvent extends GameEvent {
  final PlayerColor winner;
  final String reason;

  const GameOverEvent({required this.winner, required this.reason});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'game_over',
        'winner': winner.name,
        'reason': reason,
      };
}

class PlayerJoinedEvent extends GameEvent {
  final PlayerColor color;
  final String displayName;

  const PlayerJoinedEvent({required this.color, required this.displayName});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'player_joined',
        'color': color.name,
        'displayName': displayName,
      };
}

class PlayerLeftEvent extends GameEvent {
  final PlayerColor color;

  const PlayerLeftEvent({required this.color});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'player_left',
        'color': color.name,
      };
}

class ShieldActivatedEvent extends GameEvent {
  final PlayerColor color;

  const ShieldActivatedEvent({required this.color});

  @override
  Map<String, dynamic> toJson() => {
        'type': 'shield_activated',
        'color': color.name,
      };
}

class ShipMovedEvent extends GameEvent {
  final PlayerColor color;
  final double xFraction;

  /// Sent since the arena got altitude; older apps fly at the middle.
  final double altitude;

  const ShipMovedEvent({
    required this.color,
    required this.xFraction,
    this.altitude = 0.5,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'ship_moved',
        'color': color.name,
        'xFraction': xFraction,
        'altitude': altitude,
      };
}

/// One player's ship has been handed over to a maneuver.
///
/// It carries what the maneuver is flown against, so the same flight plays
/// out on both devices even though each ticks its own engine.
class ManeuverStartedEvent extends GameEvent {
  final PlayerColor color;
  final String maneuverId;
  final int level;
  final bool mirrored;
  final double originX;
  final double originAltitude;
  final double enemyX;
  final double enemyAltitude;

  const ManeuverStartedEvent({
    required this.color,
    required this.maneuverId,
    required this.originX,
    required this.originAltitude,
    required this.enemyX,
    required this.enemyAltitude,
    this.level = 1,
    this.mirrored = false,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'maneuver_started',
        'color': color.name,
        'maneuverId': maneuverId,
        'level': level,
        'mirrored': mirrored,
        'originX': originX,
        'originAltitude': originAltitude,
        'enemyX': enemyX,
        'enemyAltitude': enemyAltitude,
      };
}

class BattleResolvedEvent extends GameEvent {
  /// The surviving side. For [mutualDestruction] it is the attacker's
  /// color: what a version without the flag reads, as its arena gave such
  /// a battle to the attacker.
  final PlayerColor winner;

  /// Both units fell together: both pieces leave the board.
  final bool mutualDestruction;

  const BattleResolvedEvent({
    required this.winner,
    this.mutualDestruction = false,
  });

  /// Both units fell in a battle [attacker] started.
  const BattleResolvedEvent.mutualDestruction({required PlayerColor attacker})
      : winner = attacker,
        mutualDestruction = true;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'battle_resolved',
        'winner': winner.name,
        if (mutualDestruction) 'mutualDestruction': true,
      };
}
