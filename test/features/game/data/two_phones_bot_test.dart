import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbitron_tactics/core/game_logic/engine/game_engine.dart';
import 'package:orbitron_tactics/core/game_logic/engine/power_field_generator.dart';
import 'package:orbitron_tactics/core/game_logic/models/game_phase.dart';
import 'package:orbitron_tactics/core/game_logic/models/game_state.dart';
import 'package:orbitron_tactics/core/game_logic/models/move.dart';
import 'package:orbitron_tactics/core/game_logic/models/piece.dart';
import 'package:orbitron_tactics/core/game_logic/models/position.dart';
import 'package:orbitron_tactics/features/game/data/game_event.dart';
import 'package:orbitron_tactics/features/game/data/game_session.dart';
import 'package:orbitron_tactics/features/game/data/game_transport.dart';
import 'package:orbitron_tactics/features/game/presentation/providers/game_state_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// A robot that plays whole games between two phones and compares them after
/// every delivered event.
///
/// Both phones are what the lobby builds: a [GameSession] from the real
/// factory attached to a [GameStateNotifier]. Only the network is replaced.
///
///   GAME_BOT_RUNS=5000  games per mode (default 150)
///   GAME_BOT_SEED=42    replay just this seed
const _defaultRuns = 150;

/// From this ply on the robot plays to end the game, so that a game that
/// does not end is the rules' fault and not the robot's.
const _hurryFromPly = 80;
const _maxPlies = 1500;

enum _Mode { online, wifi }

void main() {
  final env = Platform.environment;
  final onlySeed = int.tryParse(env['GAME_BOT_SEED'] ?? '');
  final runs = int.tryParse(env['GAME_BOT_RUNS'] ?? '') ?? _defaultRuns;
  final seeds = onlySeed != null
      ? [onlySeed]
      : [for (var i = 0; i < runs; i++) i];

  for (final mode in _Mode.values) {
    test(
      'two phones agree after every event: ${mode.name}',
      () async {
        final coverage = _Coverage();
        for (final seed in seeds) {
          await _BotGame(mode, seed, coverage).play();
        }
        // ignore: avoid_print
        print(coverage.report(mode, seeds.length));

        if (onlySeed != null || runs < _defaultRuns) return;
        expect(
          coverage.fieldVariants.length,
          PowerFieldGenerator.variants.length,
          reason: 'some power field variants were never played',
        );
        expect(
          coverage.moved.keys.toSet(),
          PieceType.values.toSet(),
          reason: 'some piece types never moved',
        );
        if (mode == _Mode.wifi) {
          expect(coverage.battles.keys.toSet(), {
            'attacker won',
            'defender won',
            'both fell',
          });
        }
      },
      timeout: runs > _defaultRuns
          ? Timeout.none
          : const Timeout(Duration(minutes: 2)),
    );
  }
}

/// One game, fully given by its mode and seed.
class _BotGame {
  _BotGame(this.mode, this.seed, this.coverage) : random = Random(seed);

  final _Mode mode;
  final int seed;
  final _Coverage coverage;
  final Random random;
  final List<String> inputs = [];
  late final _Phone white;
  late final _Phone black;

  _Phone _phone(PlayerColor color) =>
      color == PlayerColor.white ? white : black;

  Future<void> play() async {
    final (wireW, wireB) = LocalGameTransport.createPair();
    white = _Phone(_session(PlayerColor.white, _Wire(wireW)));
    black = _Phone(_session(PlayerColor.black, _Wire(wireB)));
    try {
      await _connect();
      coverage.fieldVariants.add(_fieldsOf(white.state));
      var ply = 0;
      while (!white.state.isFinished) {
        if (ply >= _maxPlies) fail('no winner after $ply moves');
        await _turn(hurry: ply >= _hurryFromPly);
        ply++;
      }
      _expectSame('the last move');
      if (!listEquals(white.state.moveHistory, black.state.moveHistory)) {
        fail('the phones remember different games');
      }
      coverage.finished(white.state);
    } catch (e, stack) {
      Error.throwWithStackTrace(TestFailure(_failure(e)), stack);
    } finally {
      white.game.dispose();
      black.game.dispose();
    }
  }

  GameSession _session(PlayerColor color, _Wire wire) {
    final isWhite = color == PlayerColor.white;
    return switch (mode) {
      _Mode.online => GameSession.createOnlineSession(
        gameId: 'online-$seed',
        localColor: color,
        localPlayerName: color.name,
        remotePlayerName: color.opposite.name,
        client: _NoSupabase(),
        transport: wire,
      ),
      // As in the lobby, the two phones make up different game ids.
      _Mode.wifi =>
        isWhite
            ? GameSession.createLocalWifiHostSession(
                localPlayerName: color.name,
                onReady: (_) {},
                gameId: 'wifi-$seed',
                transport: wire,
              )
            : GameSession.createLocalWifiGuestSession(
                hostAddress: 'unused',
                localPlayerName: color.name,
                gameId: 'wifi-guest-$seed',
                transport: wire,
              ),
    };
  }

  /// Connects the phones in the order the lobby screens do.
  Future<void> _connect() async {
    switch (mode) {
      case _Mode.online:
        // The host waits on its channel; the joiner says it is there.
        await white.session.start();
        await black.session.start();
        black.session.transport.send(
          const PlayerJoinedEvent(
            color: PlayerColor.black,
            displayName: 'black',
          ),
        );
        black.game.attachSession(black.session);
        await _deliver(check: false);
        white.game.attachSession(white.session);
        white.game.updateRemotePlayerName('black');
      case _Mode.wifi:
        // The host is connected once the guest is. The guest's screen may
        // open before or after the host's first event.
        await black.session.start();
        await white.session.start();
        white.game.attachLocalWifiSession(white.session);
        final early = random.nextBool();
        if (early) black.game.attachLocalWifiSession(black.session);
        await _deliver(check: false);
        if (!early) black.game.attachLocalWifiSession(black.session);
    }
    _expectSame('connecting');
  }

  Future<void> _turn({required bool hurry}) async {
    final before = white.state;
    final mover = _phone(before.currentTurn);
    final waiting = _phone(before.currentTurn.opposite);
    final move = _pickMove(mover, hurry: hurry);
    final label =
        '${before.currentTurn.name} ${_at(move.from)}>${_at(move.to)}';
    inputs.add(label);

    if (random.nextInt(8) == 0) _expectRefused(waiting, move);

    if (!mover.game.tryMove(move.from, move.to)) {
      fail('a legal move was refused: $label');
    }
    coverage.move(move);
    await _deliver();

    if (mode == _Mode.wifi && move.capturedPiece != null) {
      await _battle(mover, waiting, move, attackerMustWin: hurry);
    } else if (white.state.phase == GamePhase.battle) {
      fail('a battle started without an arena');
    }
  }

  /// Fights out [move]: arena traffic, then each phone's own arena ends, in
  /// either order and not always with the same winner, because each phone
  /// runs its arena by its own clock.
  Future<void> _battle(
    _Phone attacker,
    _Phone defender,
    Move move, {
    required bool attackerMustWin,
  }) async {
    for (final phone in [attacker, defender]) {
      if (phone.state.phase != GamePhase.battle ||
          phone.game.pendingBattleMove != move) {
        fail('${phone.name} does not know which pieces fight');
      }
      _expectRefused(phone, move);
    }
    final battle = attacker.state;

    for (var i = random.nextInt(4); i > 0; i--) {
      await _arenaAction(random.nextBool() ? attacker : defender);
    }

    final color = attacker.session.localColor;
    PlayerColor? anyWinner() =>
        [color, color.opposite, null][random.nextInt(3)];
    final verdict = attackerMustWin ? color : anyWinner();
    final seenByDefender = anyWinner();
    final expected = GameEngine.resolveBattle(battle, move, verdict).$1;
    inputs.add(
      'battle: attacker saw ${verdict?.name ?? 'both fall'}, '
      'defender saw ${seenByDefender?.name ?? 'both fall'}',
    );

    final ends = [(attacker, verdict), (defender, seenByDefender)];
    for (final (phone, winner)
        in random.nextBool() ? ends : ends.reversed.toList()) {
      phone.game.resolveBattle(winner);
      await _deliver();
    }
    final wrong = _differences(defender.state, expected);
    if (wrong.isNotEmpty) {
      fail("the battle did not end as on the attacker's phone: $wrong");
    }
    coverage.battle(
      verdict == null
          ? 'both fell'
          : verdict == color
          ? 'attacker won'
          : 'defender won',
    );
    if (verdict != seenByDefender) coverage.disputed++;
  }

  /// One arena message, which must reach the other phone unchanged.
  Future<void> _arenaAction(_Phone phone) async {
    final other = _phone(phone.session.localColor.opposite);
    other.received.clear();
    switch (random.nextInt(3)) {
      case 0:
        phone.game.moveShip(random.nextDouble(), random.nextDouble());
      case 1:
        phone.game.activateShield();
      default:
        phone.game.startManeuver(
          maneuverId: 'loop',
          level: 1 + random.nextInt(3),
          mirrored: random.nextBool(),
          origin: (x: random.nextDouble(), altitude: random.nextDouble()),
          enemyAtStart: (x: random.nextDouble(), altitude: random.nextDouble()),
        );
    }
    final sent = [...phone.wire.queue];
    await _deliver();
    final got = [for (final e in other.received) jsonEncode(e.toJson())];
    if (sent.length != 1 || !listEquals(sent, got)) {
      fail('an arena message changed on the way: $sent became $got');
    }
    coverage.arenaEvents++;
  }

  void _expectRefused(_Phone phone, Move move) {
    if (phone.game.tryMove(move.from, move.to) || phone.wire.queue.isNotEmpty) {
      fail('${phone.name} moved when it must not');
    }
  }

  /// Delivers everything that is on the way, one event at a time.
  Future<void> _deliver({bool check = true}) async {
    while (true) {
      final from = [white, black].where((p) => p.wire.queue.isNotEmpty);
      if (from.isEmpty) break;
      final event = from.first.wire.deliverNext();
      // The session and then the notifier hear of it in microtasks.
      await Future<void>.delayed(Duration.zero);
      coverage.delivered++;
      if (check) _expectSame(event);
    }
    await Future<void>.delayed(Duration.zero);
  }

  void _expectSame(String after) {
    final different = [
      ..._differences(white.state, black.state),
      if (white.game.pendingBattleMove != black.game.pendingBattleMove)
        'pending battle',
    ];
    if (different.isNotEmpty) {
      fail('the phones differ in $different after $after');
    }
  }

  Move _pickMove(_Phone phone, {required bool hurry}) {
    final state = phone.state;
    final color = state.currentTurn;
    final moves = [
      for (final from in state.board.findPieces(color: color))
        for (final to in phone.game.getLegalMoves(from))
          Move(
            from: from,
            to: to,
            piece: state.board.pieceAt(from)!,
            capturedPiece: state.board.pieceAt(to),
          ),
    ];
    if (moves.isEmpty) {
      fail('${color.name} has no legal move and the game does not end');
    }
    var choice = moves;
    if (hurry) {
      // Captures, then pawns going forward: both can happen only so often.
      final forward = color == PlayerColor.white ? 1 : -1;
      final captures = [
        for (final m in moves)
          if (m.capturedPiece != null) m,
      ];
      final advances = [
        for (final m in moves)
          if (m.piece.type == PieceType.pawn &&
              m.to.row - m.from.row == forward)
            m,
      ];
      choice = captures.isNotEmpty
          ? captures
          : advances.isNotEmpty
          ? advances
          : moves;
    }
    final picked = choice[random.nextInt(choice.length)];
    // The snipe flag comes from the rules, as on the phone.
    return GameEngine.tryMove(state, picked.from, picked.to)!.moveHistory.last;
  }

  String _failure(Object error) =>
      '''
${error is TestFailure ? error.message : error}
  version ${_version()}, mode ${mode.name}, seed $seed
  white fields: ${_fieldsOf(white.state)}
  black fields: ${_fieldsOf(black.state)}
  replay: GAME_BOT_SEED=$seed flutter test test/features/game/data/two_phones_bot_test.dart --plain-name ${mode.name}
  inputs (row,col): ${inputs.join('; ')}''';
}

/// A player's phone: the session and the state its screens show.
class _Phone {
  _Phone(this.session) : game = GameStateNotifier(session.state) {
    session.transport.events.listen(received.add);
  }

  final GameSession session;
  final GameStateNotifier game;
  final List<GameEvent> received = [];

  String get name => session.localColor.name;
  _Wire get wire => session.transport as _Wire;
  GameState get state => game.state;
}

/// A [LocalGameTransport] that sends JSON, as the real ones do, and holds
/// every event until the robot delivers it.
class _Wire extends GameTransport {
  _Wire(this._inner);

  final LocalGameTransport _inner;
  final Queue<String> queue = Queue();

  /// Delivers the oldest event and returns it.
  String deliverNext() {
    final json = queue.removeFirst();
    _inner.send(GameEvent.fromJson(jsonDecode(json) as Map<String, dynamic>));
    return json;
  }

  @override
  void send(GameEvent event) {
    if (isConnected) queue.add(jsonEncode(event.toJson()));
  }

  @override
  Stream<GameEvent> get events => _inner.events;

  @override
  Stream<ConnectionStatus> get connectionStatus => _inner.connectionStatus;

  @override
  bool get isConnected => _inner.isConnected;

  @override
  Future<void> connect() => _inner.connect();

  @override
  Future<void> disconnect() => _inner.disconnect();

  @override
  void dispose() => _inner.dispose();
}

/// The online session marks its row finished and ignores a failure.
class _NoSupabase extends Fake implements SupabaseClient {}

/// What two phones must agree on. Names and user ids are each phone's own.
List<String> _differences(GameState a, GameState b) => [
  if (a.phase != b.phase) 'phase (${a.phase.name}, ${b.phase.name})',
  if (a.currentTurn != b.currentTurn) 'turn',
  if (!listEquals(a.board.powerFields, b.board.powerFields)) 'power fields',
  if (a.board.copyWith(powerFields: const []) !=
      b.board.copyWith(powerFields: const []))
    'board',
  if (a.winner != b.winner) 'winner',
  if (a.victoryCondition != b.victoryCondition) 'victory condition',
  if (a.moveCount != b.moveCount) 'move count',
  if (a.moveHistory.lastOrNull != b.moveHistory.lastOrNull) 'last move',
  for (final color in PlayerColor.values)
    if (a.playerFor(color).hasKing != b.playerFor(color).hasKing ||
        a.playerFor(color).hasQueen != b.playerFor(color).hasQueen)
      '${color.name} royals',
];

String _at(Position p) => '${p.row},${p.col}';

String _fieldsOf(GameState state) =>
    state.board.powerFields.map((f) => _at(f.position)).join(' ');

String _version() =>
    RegExp(
      r'^version: *(\S+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())?.group(1) ??
    'unknown';

class _Coverage {
  final Set<String> fieldVariants = {};
  final Map<PieceType, int> moved = {};
  final Map<String, int> battles = {};
  final Map<String, int> endings = {};
  int captures = 0;
  int snipes = 0;
  int lastWarriorMoves = 0;
  int disputed = 0;
  int arenaEvents = 0;
  int delivered = 0;
  int moves = 0;
  int longest = 0;

  void move(Move move) {
    moves++;
    moved.update(move.piece.type, (n) => n + 1, ifAbsent: () => 1);
    if (move.capturedPiece != null) captures++;
    if (move.isSnipe) snipes++;
    if (move.piece.isLastWarrior) lastWarriorMoves++;
  }

  void battle(String outcome) =>
      battles.update(outcome, (n) => n + 1, ifAbsent: () => 1);

  void finished(GameState state) {
    longest = max(longest, state.moveCount);
    final how = state.victoryCondition!.map(
      royalElimination: (_) => 'royal elimination',
      infiltration: (_) => 'infiltration',
      powerFieldDomination: (_) => 'power fields',
      abandonment: (_) => 'abandonment',
    );
    endings.update(how, (n) => n + 1, ifAbsent: () => 1);
  }

  String report(_Mode mode, int games) =>
      '''
Two phones, ${mode.name}: $games games, $moves moves (longest $longest), $delivered events
  endings: $endings
  moved: ${moved.map((type, n) => MapEntry(type.name, n))}
  captures: $captures, snipes: $snipes, last warrior moves: $lastWarriorMoves
  battles: $battles, phones saw another winner: $disputed, arena events: $arenaEvents
  power field variants: ${fieldVariants.length}/${PowerFieldGenerator.variants.length}''';
}
