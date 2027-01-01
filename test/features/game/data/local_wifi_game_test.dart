@Tags(['slow'])
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbitron_tactics/core/game_logic/engine/power_field_generator.dart';
import 'package:orbitron_tactics/core/game_logic/models/position.dart';
import 'package:orbitron_tactics/features/game/data/game_session.dart';

/// The one test over the real WiFi transport. It opens the game's fixed port,
/// so it stays out of CI; the robot in two_phones_bot_test covers the rules.
void main() {
  test(
    'a guest gets the host power fields and moves over a real socket',
    () async {
      const hostId = 'wifi-host';
      final fields = PowerFieldGenerator.generate(hostId);
      var n = 0;
      while (listEquals(PowerFieldGenerator.generate('guest-$n'), fields)) {
        n++;
      }

      final ready = Completer<void>();
      final host = GameSession.createLocalWifiHostSession(
        localPlayerName: 'Host',
        onReady: (_) => ready.complete(),
        gameId: hostId,
      );
      final guest = GameSession.createLocalWifiGuestSession(
        hostAddress: 'localhost:42069',
        localPlayerName: 'Guest',
        gameId: 'guest-$n',
      );
      addTearDown(host.dispose);
      addTearDown(guest.dispose);

      final hostStarted = host.start();
      await ready.future;
      await guest.start();
      await hostStarted;
      await _until(() => listEquals(guest.state.board.powerFields, fields));

      const to = Position(row: 2, col: 3);
      expect(host.tryMove(const Position(row: 1, col: 4), to), isTrue);
      await _until(() => guest.isMyTurn);
      expect(guest.state.board, host.state.board);
    },
  );
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  expect(done(), isTrue, reason: 'the event did not arrive in 4 s');
}
