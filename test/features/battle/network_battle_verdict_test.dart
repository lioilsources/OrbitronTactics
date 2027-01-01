import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbitron_tactics/core/game_logic/engine/battle_engine.dart';
import 'package:orbitron_tactics/core/game_logic/models/piece.dart';
import 'package:orbitron_tactics/core/game_logic/models/upgrade_profile.dart';
import 'package:orbitron_tactics/features/battle/presentation/providers/battle_state_provider.dart';
import 'package:orbitron_tactics/features/game/data/game_event.dart';
import 'package:orbitron_tactics/features/game/data/game_session.dart';
import 'package:orbitron_tactics/features/game/data/game_transport.dart';
import 'package:orbitron_tactics/features/game/presentation/providers/game_state_provider.dart';

void main() {
  test("the defender's arena ends the way the attacker's phone says", () async {
    final (attackerSide, defenderSide) = LocalGameTransport.createPair();
    await attackerSide.connect();
    final guest = GameSession.createLocalWifiGuestSession(
      hostAddress: 'unused',
      localPlayerName: 'Guest',
      transport: defenderSide,
    );
    await guest.start();

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameStateProvider.notifier).attachLocalWifiSession(guest);
    final arena = container.read(battleStateProvider.notifier);

    void startBattle() => arena.startBattle(
      initial: BattleEngine.createBattle(
        attacker: const Piece(type: PieceType.knight, color: PlayerColor.white),
        defender: const Piece(type: PieceType.queen, color: PlayerColor.black),
        attackerUpgrades: const UpgradeProfile(),
        defenderUpgrades: const UpgradeProfile(),
      ),
      attackerColor: PlayerColor.white,
    );

    startBattle();
    attackerSide.send(const BattleResolvedEvent(winner: PlayerColor.white));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(battleStateProvider)!.isFinished, isTrue);
    expect(container.read(battleStateProvider)!.winner, PlayerColor.white);

    startBattle();
    attackerSide.send(
      const BattleResolvedEvent.mutualDestruction(attacker: PlayerColor.white),
    );
    await Future<void>.delayed(Duration.zero);
    expect(container.read(battleStateProvider)!.isMutualDestruction, isTrue);

    attackerSide.dispose();
  });
}
