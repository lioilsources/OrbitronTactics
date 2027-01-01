import 'dart:async';
import '../../../core/game_logic/engine/game_engine.dart';
import '../../../core/game_logic/models/formation.dart';
import '../../../core/game_logic/models/game_phase.dart';
import '../../../core/game_logic/models/game_state.dart';
import '../../../core/game_logic/models/move.dart';
import '../../../core/game_logic/models/piece.dart';
import '../../../core/game_logic/models/player.dart';
import '../../../core/game_logic/models/spot.dart';
import '../../../core/game_logic/models/position.dart';
import '../../../core/game_logic/models/victory_condition.dart';
import '../../../core/game_logic/validators/move_validator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'game_event.dart';
import 'game_repository.dart';
import 'game_transport.dart';
import 'local_wifi_game_transport.dart';
import 'supabase_game_transport.dart';

/// Coordinates multiplayer game flow over a [GameTransport].
///
/// Each player has their own [GameSession] instance. The session:
/// - Validates and applies local moves
/// - Sends moves to the opponent via transport
/// - Receives and applies opponent moves
/// - Manages formation phase
/// - Detects opponent disconnect via transport connection status
class GameSession {
  final PlayerColor localColor;
  final GameTransport transport;
  final _stateController = StreamController<GameState>.broadcast();
  final _disconnectController = StreamController<void>.broadcast();
  StreamSubscription<GameEvent>? _eventSub;
  StreamSubscription<ConnectionStatus>? _connectionSub;

  GameState _state;

  GameSession({
    required this.localColor,
    required this.transport,
    required GameState initialState,
    this.battleMode = false,
    this.announcesPowerFields = false,
  }) : _state = initialState;

  /// Current game state.
  GameState get state => _state;

  /// Stream of state updates (both local and remote).
  Stream<GameState> get stateStream => _stateController.stream;

  /// Fires when the opponent disconnects.
  Stream<void> get onOpponentDisconnect => _disconnectController.stream;

  /// Whether it's this player's turn.
  bool get isMyTurn => _state.currentTurn == localColor && !_state.isFinished;

  /// Start listening for remote events and connection status.
  Future<void> start() async {
    // Listen first: the opponent's first event may arrive together with the
    // connection, and a broadcast stream drops what nobody listens to.
    _eventSub = transport.events.listen(_handleRemoteEvent);
    _connectionSub = transport.connectionStatus.listen(_handleConnectionStatus);
    await transport.connect();
    if (announcesPowerFields) {
      transport.send(GameStartedEvent(powerFields: _state.board.powerFields));
    }
  }

  void _handleConnectionStatus(ConnectionStatus status) {
    if (status == ConnectionStatus.opponentLeft && !_state.isFinished) {
      _disconnectController.add(null);
    }
  }

  /// Claim victory by abandonment (opponent disconnected).
  void claimVictory() {
    if (_state.isFinished) return;
    _state = _state.copyWith(
      phase: GamePhase.finished,
      winner: localColor,
      victoryCondition: const VictoryCondition.abandonment(),
    );
    _stateController.add(_state);
  }

  /// Whether this session uses the battle arena (localWifi mode).
  final bool battleMode;

  /// Whether this side tells the opponent its power fields once connected.
  /// The WiFi host does: the two phones do not share a game id to draw the
  /// same fields from, as online players do.
  final bool announcesPowerFields;

  /// The capture move that is pending battle resolution.
  Move? _pendingBattleMove;
  Move? get pendingBattleMove => _pendingBattleMove;

  /// Submit a local move. Returns true if valid and applied.
  /// In battle mode, returns the pending Move when a capture triggers battle.
  bool tryMove(Position from, Position to) {
    if (!isMyTurn) return false;

    // Validate piece belongs to local player
    final piece = _state.board.pieceAt(from);
    if (piece == null || piece.color != localColor) return false;

    final move = MoveValidator.createMove(_state, from, to);
    if (move == null) return false;

    // In battle mode, store the pending move before entering battle phase
    if (battleMode && move.capturedPiece != null) {
      _pendingBattleMove = move;
    }

    // Apply locally (triggers battle phase if battleMode + capture)
    _state = GameEngine.applyMove(_state, move, triggerBattle: battleMode);
    _stateController.add(_state);

    // Send to opponent
    transport.send(MoveMadeEvent(move: move));

    // Check game over
    if (_state.isFinished) {
      transport.send(GameOverEvent(
        winner: _state.winner!,
        reason: _state.victoryCondition.toString(),
      ));
    }

    return true;
  }

  /// Signal shield activation for local player to opponent.
  void sendShieldActivated() {
    if (_state.phase != GamePhase.battle) return;
    transport.send(ShieldActivatedEvent(color: localColor));
  }

  /// Signal local ship movement to opponent.
  void sendShipMoved(double xFraction, double altitude) {
    if (_state.phase != GamePhase.battle) return;
    transport.send(ShipMovedEvent(
      color: localColor,
      xFraction: xFraction,
      altitude: altitude,
    ));
  }

  /// Signal a maneuver the local player just started, with what it is flown
  /// against, so the opponent's engine flies the same path.
  void sendManeuverStarted({
    required String maneuverId,
    required int level,
    required bool mirrored,
    required Spot origin,
    required Spot enemyAtStart,
  }) {
    if (_state.phase != GamePhase.battle) return;
    transport.send(ManeuverStartedEvent(
      color: localColor,
      maneuverId: maneuverId,
      level: level,
      mirrored: mirrored,
      originX: origin.x,
      originAltitude: origin.altitude,
      enemyX: enemyAtStart.x,
      enemyAltitude: enemyAtStart.altitude,
    ));
  }

  /// Resolve the current battle with the given winner; null when both
  /// units fell together. Each phone runs the arena by its own clock and may
  /// see another winner, so the attacker's phone decides; the defender's
  /// waits for its [BattleResolvedEvent].
  void resolveBattle(PlayerColor? winner) {
    if (_state.phase != GamePhase.battle) return;
    final pending = _pendingBattleMove;
    if (pending == null || pending.piece.color != localColor) return;

    final (newState, _) = GameEngine.resolveBattle(_state, pending, winner);
    _pendingBattleMove = null;
    _state = newState;
    _stateController.add(_state);
    transport.send(winner == null
        ? BattleResolvedEvent.mutualDestruction(attacker: pending.piece.color)
        : BattleResolvedEvent(winner: winner));

    if (_state.isFinished) {
      transport.send(GameOverEvent(
        winner: _state.winner!,
        reason: _state.victoryCondition.toString(),
      ));
    }
  }

  /// Get legal moves for a piece (only if it's our piece and our turn).
  List<Position> getLegalMoves(Position position) {
    if (!isMyTurn) return const [];
    final piece = _state.board.pieceAt(position);
    if (piece == null || piece.color != localColor) return const [];
    return MoveValidator.getLegalMoves(_state, position);
  }

  /// Lock formation for the local player.
  void lockFormation(Formation formation) {
    _state = GameEngine.applyFormation(_state, localColor, formation);
    _stateController.add(_state);

    transport.send(FormationLockedEvent(
      color: localColor,
      formation: formation,
    ));

    if (_state.phase == GamePhase.playing) {
      transport.send(const GameStartedEvent());
    }
  }

  void _handleRemoteEvent(GameEvent event) {
    switch (event) {
      case MoveMadeEvent(:final move):
        // Validate the remote move (anti-cheat for future server mode)
        if (_state.currentTurn != localColor) {
          if (battleMode && move.capturedPiece != null) {
            _pendingBattleMove = move;
          }
          _state =
              GameEngine.applyMove(_state, move, triggerBattle: battleMode);
          _stateController.add(_state);
        }
      case FormationLockedEvent(:final color, :final formation):
        if (color != localColor) {
          _state = GameEngine.applyFormation(_state, color, formation);
          _stateController.add(_state);
        }
      case GameStartedEvent(:final powerFields):
        // The phase already changed in applyFormation
        if (powerFields != null) {
          _state = _state.copyWith(
              board: _state.board.copyWith(powerFields: powerFields));
          _stateController.add(_state);
        }
      case GameOverEvent():
        // State already reflects game over from applyMove
        break;
      case PlayerJoinedEvent():
        // Handled in lobby
        break;
      case PlayerLeftEvent():
        if (!_state.isFinished) {
          _disconnectController.add(null);
        }
      case ShieldActivatedEvent():
      case ShipMovedEvent():
      case ManeuverStartedEvent():
        // Handled by battleStateProvider via the event stream
        break;
      case BattleResolvedEvent(:final winner, :final mutualDestruction):
        // The attacker's phone decided the battle; see [resolveBattle]
        if (_state.phase == GamePhase.battle && _pendingBattleMove != null) {
          final (newState, _) = GameEngine.resolveBattle(_state,
              _pendingBattleMove!, mutualDestruction ? null : winner);
          _pendingBattleMove = null;
          _state = newState;
          _stateController.add(_state);
        }
    }
  }

  /// Clean up resources.
  void dispose() {
    _eventSub?.cancel();
    _connectionSub?.cancel();
    transport.dispose();
    _stateController.close();
    _disconnectController.close();
  }

  /// Create a local hot-seat game with two paired sessions.
  /// Returns (whiteSession, blackSession).
  static (GameSession, GameSession) createLocalGame({
    String? gameId,
  }) {
    final id = gameId ?? 'local-${DateTime.now().millisecondsSinceEpoch}';
    final (transportW, transportB) = LocalGameTransport.createPair();

    final initialState = GameEngine.createGame(
      gameId: id,
      playerWhite: const Player(
        userId: 'local-white',
        displayName: 'White',
        color: PlayerColor.white,
      ),
      playerBlack: const Player(
        userId: 'local-black',
        displayName: 'Black',
        color: PlayerColor.black,
      ),
    );

    // Apply default formations for quick start
    var withWhite = GameEngine.applyFormation(
      initialState,
      PlayerColor.white,
      GameEngine.defaultFormation(PlayerColor.white),
    );
    var ready = GameEngine.applyFormation(
      withWhite,
      PlayerColor.black,
      GameEngine.defaultFormation(PlayerColor.black),
    );

    final whiteSession = GameSession(
      localColor: PlayerColor.white,
      transport: transportW,
      initialState: ready,
    );
    final blackSession = GameSession(
      localColor: PlayerColor.black,
      transport: transportB,
      initialState: ready,
    );

    return (whiteSession, blackSession);
  }

  /// Create a local WiFi session for the host player.
  /// Tests pass [gameId] and [transport] to replay a game without a network.
  static GameSession createLocalWifiHostSession({
    required String localPlayerName,
    required void Function(String address) onReady,
    String? gameId,
    GameTransport? transport,
  }) {
    final id = gameId ?? 'wifi-${DateTime.now().millisecondsSinceEpoch}';
    final initialState = _buildWifiInitialState(id, localPlayerName, 'Guest');
    return GameSession(
      localColor: PlayerColor.white,
      transport: transport ?? HostWifiTransport(onReady: onReady),
      initialState: initialState,
      battleMode: true,
      announcesPowerFields: true,
    );
  }

  /// Create a local WiFi session for the guest player. Its own power fields
  /// only stand until the host's arrive.
  /// Tests pass [gameId] and [transport] to replay a game without a network.
  static GameSession createLocalWifiGuestSession({
    required String hostAddress,
    required String localPlayerName,
    String? gameId,
    GameTransport? transport,
  }) {
    final id = gameId ?? 'wifi-guest-${DateTime.now().millisecondsSinceEpoch}';
    final initialState = _buildWifiInitialState(id, 'Host', localPlayerName);
    return GameSession(
      localColor: PlayerColor.black,
      transport: transport ?? GuestWifiTransport(hostAddress: hostAddress),
      initialState: initialState,
      battleMode: true,
    );
  }

  static GameState _buildWifiInitialState(
      String id, String whiteName, String blackName) {
    final state = GameEngine.createGame(
      gameId: id,
      playerWhite:
          Player(userId: 'wifi-white', displayName: whiteName, color: PlayerColor.white),
      playerBlack:
          Player(userId: 'wifi-black', displayName: blackName, color: PlayerColor.black),
    );
    var withWhite = GameEngine.applyFormation(
        state, PlayerColor.white, GameEngine.defaultFormation(PlayerColor.white));
    return GameEngine.applyFormation(
        withWhite, PlayerColor.black, GameEngine.defaultFormation(PlayerColor.black));
  }

  /// Create an online game session via Supabase Broadcast.
  /// Tests pass [transport] to play without a server.
  static GameSession createOnlineSession({
    required String gameId,
    required PlayerColor localColor,
    required String localPlayerName,
    required String remotePlayerName,
    required SupabaseClient client,
    GameTransport? transport,
  }) {
    final initialState = GameEngine.createGame(
      gameId: gameId,
      playerWhite: Player(
        userId: localColor == PlayerColor.white ? 'local' : 'remote',
        displayName: localColor == PlayerColor.white
            ? localPlayerName
            : remotePlayerName,
        color: PlayerColor.white,
      ),
      playerBlack: Player(
        userId: localColor == PlayerColor.black ? 'local' : 'remote',
        displayName: localColor == PlayerColor.black
            ? localPlayerName
            : remotePlayerName,
        color: PlayerColor.black,
      ),
    );

    // Apply default formations for now (formation selection comes in Phase 2)
    var withWhite = GameEngine.applyFormation(
      initialState,
      PlayerColor.white,
      GameEngine.defaultFormation(PlayerColor.white),
    );
    var ready = GameEngine.applyFormation(
      withWhite,
      PlayerColor.black,
      GameEngine.defaultFormation(PlayerColor.black),
    );

    final session = GameSession(
      localColor: localColor,
      transport: transport ??
          SupabaseGameTransport(
            gameId: gameId,
            localColorName: localColor.name,
            client: client,
          ),
      initialState: ready,
    );
    // Mark the row finished at once instead of leaving it 'playing' until
    // the 24 h cleanup. Both players may do it; a failure only means the
    // cleanup takes the row later.
    unawaited(session.stateStream
        .firstWhere((state) => state.phase == GamePhase.finished)
        .then<void>((_) => GameRepository(client).finishGame(gameId))
        .catchError((Object _) {}));
    return session;
  }
}
