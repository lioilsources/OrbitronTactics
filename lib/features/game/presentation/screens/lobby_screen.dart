import 'dart:async';

import 'package:cute_kid_fonts/cute_kid_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/game_logic/board/board_geometry.dart';
import '../../../../core/game_logic/board/board_spec.dart';
import '../../../../core/ai/ai_difficulty.dart';
import '../../../../core/game_logic/models/piece.dart';
import '../../data/game_event.dart';
import '../../data/game_repository.dart';
import '../../data/game_session.dart';
import '../providers/game_state_provider.dart';
import '../providers/lobby_providers.dart';
import 'game_screen.dart';
import '../../../comcenter/presentation/screens/comcenter_screen.dart';
import '../../../progress/presentation/providers/fleet_progress_provider.dart';
import '../../../onboarding/presentation/how_to_play_screen.dart';
import '../../../onboarding/presentation/onboarding_provider.dart';
import '../../../telemetry/presentation/telemetry_provider.dart';
import '../../../../l10n/l10n.dart';
import '../../../battle/data/fleet_skin.dart';
import '../../../battle/data/unit_art.dart';
import '../providers/piece_skin_provider.dart';

// Last single-player setup picked in the lobby, kept for the app session.
final _singlePlayerDifficultyProvider =
    StateProvider<AiDifficulty>((ref) => AiDifficulty.medium);
final _singlePlayerColorProvider =
    StateProvider<PlayerColor>((ref) => PlayerColor.white);

/// The boards the lobby offers for single player and local games.
const _lobbyBoards = [BoardSpec.classic8, BoardSpec.hex6];
final _boardSpecProvider =
    StateProvider<BoardSpec>((ref) => BoardSpec.classic8);

class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key});

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _nameSeeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_nameSeeded) {
      _nameSeeded = true;
      _nameController.text = context.l10n.defaultPlayerName;
    }
  }

  @override
  void initState() {
    super.initState();
    // The rules are unusual: a new player sees them before the first game.
    final onboarding = ref.read(onboardingStoreProvider);
    if (!onboarding.howToPlaySeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        onboarding.markHowToPlaySeen();
        _showHowToPlay();
      });
    }
  }

  void _showHowToPlay() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const HowToPlayScreen()),
      );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _trackGameStarted(GameMode mode,
          [AiDifficulty? difficulty, BoardSpec? board]) =>
      ref.read(telemetryProvider).event('game_started', {
        'mode': mode.name,
        if (difficulty != null) 'difficulty': difficulty.name,
        if (board != null) 'board': board.id,
      });

  Future<void> _startSinglePlayer() async {
    final setup =
        await showDialog<({AiDifficulty difficulty, PlayerColor color})>(
      context: context,
      builder: (_) => const _SinglePlayerDialog(),
    );
    if (setup == null || !mounted) return;

    final name = _nameController.text.trim();
    final spec = ref.read(_boardSpecProvider);
    ref.read(gameStateProvider.notifier).startSinglePlayerGame(
          profile: AiProfile.of(setup.difficulty),
          humanColor: setup.color,
          humanName: name.isEmpty ? context.l10n.defaultPlayerName : name,
          spec: spec,
        );
    _trackGameStarted(GameMode.singlePlayer, setup.difficulty, spec);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  Future<void> _createGame() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(gameRepositoryProvider);
      final playerName = _nameController.text.trim();
      if (playerName.isEmpty) return;

      final gameId = await repo.createGame(playerName: playerName);

      if (!mounted) return;
      // Signed in now: the lobby may list open games from here on.
      ref.read(onlineLobbyProvider.notifier).state = true;

      // Navigate to waiting screen, then start game when opponent joins
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _WaitingScreen(
            gameId: gameId,
            playerName: playerName,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.errorCreatingGame('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _joinGame(GameLobbyEntry entry) async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(gameRepositoryProvider);
      final playerName = _nameController.text.trim();
      if (playerName.isEmpty) return;

      await repo.joinGame(gameId: entry.gameId, playerName: playerName);

      if (!mounted) return;

      // Create session as black (joiner is always black)
      final session = GameSession.createOnlineSession(
        gameId: entry.gameId,
        localColor: PlayerColor.black,
        localPlayerName: playerName,
        remotePlayerName: entry.hostName,
        client: Supabase.instance.client,
      );
      await session.start();

      // Notify the host that we've joined
      session.transport.send(PlayerJoinedEvent(
        color: PlayerColor.black,
        displayName: playerName,
      ));

      if (!mounted) {
        session.dispose();
        return;
      }

      ref.read(gameStateProvider.notifier).attachSession(session);
      _trackGameStarted(GameMode.multiplayer);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const GameScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                e is GameNotOpen
                    ? context.l10n.gameNotOpen
                    : context.l10n.errorJoiningGame('$e')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startLocalGame() {
    final spec = ref.read(_boardSpecProvider);
    ref.read(gameStateProvider.notifier).startNewGame(spec: spec);
    _trackGameStarted(GameMode.hotSeat, null, spec);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  Future<void> _hostLocalWifi() async {
    setState(() => _isLoading = true);
    try {
      final playerName = _nameController.text.trim().isEmpty
          ? context.l10n.defaultHostName
          : _nameController.text.trim();

      final session = GameSession.createLocalWifiHostSession(
        localPlayerName: playerName,
        onReady: (addr) {
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => _WifiHostDialog(address: addr),
            );
          }
        },
      );

      await session.start(); // blocks until guest connects

      if (!mounted) {
        session.dispose();
        return;
      }
      Navigator.of(context).pop(); // close dialog
      ref.read(gameStateProvider.notifier).attachLocalWifiSession(session);
      _trackGameStarted(GameMode.localWifi);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const GameScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.errorWifiHost('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _joinLocalWifi() async {
    final defaultGuestName = context.l10n.defaultGuestName;
    final ip = await showDialog<String>(
      context: context,
      builder: (_) => const _WifiJoinDialog(),
    );
    if (ip == null || ip.isEmpty || !mounted) return;

    setState(() => _isLoading = true);
    try {
      final playerName = _nameController.text.trim().isEmpty
          ? defaultGuestName
          : _nameController.text.trim();

      final session = GameSession.createLocalWifiGuestSession(
        hostAddress: ip.contains(':') ? ip : '$ip:42069',
        localPlayerName: playerName,
      );
      await session.start();

      if (!mounted) {
        session.dispose();
        return;
      }
      ref.read(gameStateProvider.notifier).attachLocalWifiSession(session);
      _trackGameStarted(GameMode.localWifi);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const GameScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.errorWifiJoin('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(onlineLobbyProvider);
    final waitingGames = online ? ref.watch(waitingGamesProvider) : null;
    final l10n = context.l10n;

    final kid = KidTheme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B2A8C), Color(0xFF2A4BA0), Color(0xFF1E6F8C)],
          ),
        ),
        child: SafeArea(
          child: Center(
            // Tablets keep a phone-width column.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: BubbleText(
                              l10n.appTitle,
                              palette: KidPalette.lemon,
                              size: 44,
                            ),
                          ),
                        ),
                        _RoundIconButton(
                          icon: Icons.help_outline_rounded,
                          color: const Color(0xFF4FC3F7),
                          tooltip: l10n.howToPlayTooltip,
                          onPressed: _showHowToPlay,
                        ),
                        const SizedBox(width: 8),
                        _RoundIconButton(
                          icon: Icons.military_tech_rounded,
                          color: const Color(0xFFFFB74D),
                          tooltip: l10n.comcenterTooltip,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ComcenterScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        // Player name
                        TextField(
                          controller: _nameController,
                          style: kid.style(
                            KidRole.body,
                            color: Colors.white,
                            size: 20,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.lobbyYourName,
                            labelStyle: kid.style(
                              KidRole.body,
                              color: Colors.white70,
                              size: 16,
                            ),
                            prefixIcon: const Icon(
                              Icons.face_rounded,
                              color: Color(0xFFFFDC5C),
                              size: 30,
                            ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.12),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _WorldCard(),
                        const SizedBox(height: 16),
                        const _BoardPicker(),
                        const SizedBox(height: 20),

                        _KidButton(
                          label: l10n.lobbySinglePlayer,
                          icon: Icons.smart_toy_rounded,
                          color: const Color(0xFFFF8A3D),
                          big: true,
                          onPressed: _isLoading ? null : _startSinglePlayer,
                        ),
                        const SizedBox(height: 14),
                        _KidButton(
                          label: l10n.lobbyLocalGame,
                          icon: Icons.people_alt_rounded,
                          color: const Color(0xFF43B581),
                          onPressed: _isLoading ? null : _startLocalGame,
                        ),
                        const SizedBox(height: 24),

                        // Playing with someone on another device
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _KidButton(
                                      label: l10n.lobbyHostWifi,
                                      icon: Icons.wifi_rounded,
                                      color: const Color(0xFF26A69A),
                                      small: true,
                                      onPressed: _isLoading
                                          ? null
                                          : _hostLocalWifi,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _KidButton(
                                      label: l10n.lobbyJoinWifi,
                                      icon: Icons.wifi_find_rounded,
                                      color: const Color(0xFF26A69A),
                                      small: true,
                                      onPressed: _isLoading
                                          ? null
                                          : _joinLocalWifi,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.lobbyWifiHint,
                                textAlign: TextAlign.center,
                                style: kid.style(
                                  KidRole.body,
                                  color: Colors.white60,
                                  size: 13,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _KidButton(
                                label: l10n.lobbyCreateGame,
                                icon: Icons.add_rounded,
                                color: const Color(0xFF5C6BC0),
                                small: true,
                                onPressed: _isLoading ? null : _createGame,
                              ),
                              if (waitingGames == null) ...[
                                const SizedBox(height: 10),
                                _KidButton(
                                  label: l10n.lobbyShowOpenGames,
                                  icon: Icons.public_rounded,
                                  color: const Color(0xFF5C6BC0),
                                  small: true,
                                  onPressed: () =>
                                      ref
                                              .read(
                                                onlineLobbyProvider.notifier,
                                              )
                                              .state =
                                          true,
                                ),
                              ],
                              if (waitingGames != null) ...[
                                const SizedBox(height: 10),
                                _OpenGames(
                                  games: waitingGames,
                                  busy: _isLoading,
                                  onJoin: _joinGame,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: LinearProgressIndicator(),
                          ),
                        const SizedBox(height: 12),
                        // Opens the store page, never the native dialog.
                        Center(
                          child: TextButton.icon(
                            onPressed: Ol1nLiveOps.review.openStorePage,
                            icon: const Icon(Icons.star_rounded,
                                color: Color(0xFFFFDC5C)),
                            label: Text(
                              l10n.lobbyRateApp,
                              style: KidTheme.of(context).style(KidRole.dialog,
                                  color: Colors.white,
                                  size: 17,
                                  forText: l10n.lobbyRateApp),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SinglePlayerDialog extends ConsumerWidget {
  const _SinglePlayerDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final difficulty = ref.watch(_singlePlayerDifficultyProvider);
    final color = ref.watch(_singlePlayerColorProvider);
    final l10n = context.l10n;
    final skin = ref.watch(pieceSkinProvider).skin;

    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: Row(
        children: [
          const Icon(Icons.smart_toy, color: Colors.deepPurpleAccent),
          const SizedBox(width: 8),
          Text(l10n.lobbySinglePlayer,
              style: const TextStyle(color: Colors.white)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DialogLabel(l10n.singlePlayerDifficulty),
          SegmentedButton<AiDifficulty>(
            segments: [
              for (final option in AiDifficulty.values)
                ButtonSegment(
                    value: option, label: Text(l10n.difficultyName(option))),
            ],
            selected: {difficulty},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => ref
                .read(_singlePlayerDifficultyProvider.notifier)
                .state = selection.first,
          ),
          const SizedBox(height: 12),
          _DialogLabel(l10n.singlePlayerAiFleets),
          for (final option in AiDifficulty.values)
            _FleetRow(difficulty: option, selected: option == difficulty),
          const SizedBox(height: 16),
          _DialogLabel(l10n.singlePlayerYourSide),
          SegmentedButton<PlayerColor>(
            segments: [
              for (final side in PlayerColor.values)
                ButtonSegment(
                    value: side, label: Text(skin.sideName(l10n, side))),
            ],
            selected: {color},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => ref
                .read(_singlePlayerColorProvider.notifier)
                .state = selection.first,
          ),
          const SizedBox(height: 8),
          Text(
            color == PlayerColor.white
                ? l10n.singlePlayerYouMoveFirst
                : l10n.singlePlayerAiMovesFirst,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context)
              .pop((difficulty: difficulty, color: color)),
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.start),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// One AI fleet's progress: upgrade levels, unspent credits and record.
class _FleetRow extends ConsumerWidget {
  final AiDifficulty difficulty;
  final bool selected;

  const _FleetRow({required this.difficulty, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fleet =
        ref.watch(fleetProgressProvider(AiProfile.of(difficulty).identity));
    final l10n = context.l10n;
    final style = TextStyle(
      color: selected ? Colors.white : Colors.grey.shade600,
      fontSize: 12,
      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              l10n.difficultyName(difficulty),
              style: style,
            ),
          ),
          Icon(
            Icons.star,
            size: 12,
            color: selected ? Colors.amber : Colors.grey.shade700,
          ),
          const SizedBox(width: 2),
          Text('${fleet.totalLevels}', style: style),
          const Spacer(),
          Text(l10n.creditsAmount(fleet.credits), style: style),
          const SizedBox(width: 12),
          Text(l10n.fleetRecord(fleet.wins, fleet.losses), style: style),
        ],
      ),
    );
  }
}

/// A chunky, rounded button with a darker edge under it, sized for small
/// fingers.
class _KidButton extends StatelessWidget {
  const _KidButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.big = false,
    this.small = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final bool big;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final face = enabled ? color : color.withValues(alpha: 0.45);
    final edge = Color.lerp(face, Colors.black, 0.35)!;
    final radius = BorderRadius.circular(big ? 32 : 26);
    final fontSize = big ? 26.0 : (small ? 16.0 : 21.0);
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: small ? 1 : 2,
      style: KidTheme.of(context).style(
        KidRole.dialog,
        color: Colors.white,
        size: fontSize,
        forText: label,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 5))],
      ),
      child: Material(
        color: face,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: big ? 20 : (small ? 10 : 15),
            ),
            child: small
                // Small buttons sit two in a row: icon above a one-line label.
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: Colors.white, size: fontSize * 1.3),
                      const SizedBox(height: 2),
                      FittedBox(fit: BoxFit.scaleDown, child: text),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: Colors.white, size: fontSize * 1.3),
                      const SizedBox(width: 10),
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A round, colored icon button for the top bar.
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white, width: 2.5),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

/// The chosen world as a card: its two kings face each other under the
/// world's name. Tapping it opens the world picker in the Comcenter.
class _WorldCard extends ConsumerWidget {
  const _WorldCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final world = ref.watch(pieceSkinProvider).skin;
    final kid = KidTheme.of(context);
    final name = world.displayName(l10n);

    Widget figure(PlayerColor color) {
      final art = unitArt(world, FleetSkin.fallback, PieceType.king, color);
      final image = Image.asset(art.asset, width: 96, height: 96);
      return art.mirrored ? Transform.flip(flipX: true, child: image) : image;
    }

    final radius = BorderRadius.circular(28);
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ComcenterScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              figure(PlayerColor.white),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      l10n.worldTitle,
                      style: kid.style(
                        KidRole.body,
                        color: Colors.white70,
                        size: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: kid.style(
                        KidRole.dialog,
                        color: Colors.white,
                        size: 22,
                        forText: name,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFDC5C),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        l10n.worldChange,
                        style: kid.style(
                          KidRole.dialog,
                          color: const Color(0xFF7A5C00),
                          size: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              figure(PlayerColor.black),
            ],
          ),
        ),
      ),
    );
  }
}

/// Classic or hex board for the next single player or local game, as two
/// big tiles.
class _BoardPicker extends ConsumerWidget {
  const _BoardPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final kid = KidTheme.of(context);
    final spec = ref.watch(_boardSpecProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final option in _lobbyBoards) ...[
              if (option != _lobbyBoards.first) const SizedBox(width: 12),
              Expanded(
                child: _BoardTile(
                  hex: option.geometry is HexGeometry,
                  label: option.geometry is HexGeometry
                      ? l10n.lobbyBoardHex
                      : l10n.lobbyBoardClassic,
                  selected: option == spec,
                  onTap: () =>
                      ref.read(_boardSpecProvider.notifier).state = option,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.lobbyBoardHint,
          style: kid.style(KidRole.body, color: Colors.white60, size: 13),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _BoardTile extends StatelessWidget {
  const _BoardTile({
    required this.hex,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final bool hex;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Material(
      color: selected
          ? const Color(0xFFFFDC5C)
          : Colors.white.withValues(alpha: 0.12),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(
                hex ? Icons.hexagon_rounded : Icons.grid_on_rounded,
                size: 40,
                color: selected ? const Color(0xFF7A5C00) : Colors.white70,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: KidTheme.of(context).style(
                  KidRole.dialog,
                  color: selected ? const Color(0xFF7A5C00) : Colors.white,
                  size: 17,
                  forText: label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The open online games, shown once the player asked for them.
class _OpenGames extends StatelessWidget {
  const _OpenGames({
    required this.games,
    required this.busy,
    required this.onJoin,
  });

  final AsyncValue<List<GameLobbyEntry>> games;
  final bool busy;
  final void Function(GameLobbyEntry) onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kid = KidTheme.of(context);
    final muted = kid.style(KidRole.body, color: Colors.white60, size: 14);
    return games.when(
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.lobbyNoOpenGames,
              textAlign: TextAlign.center,
              style: muted,
            ),
          );
        }
        return Column(
          children: [
            for (final game in list)
              Card(
                color: Colors.white.withValues(alpha: 0.12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF5C6BC0),
                    child: Icon(Icons.face_rounded, color: Colors.white),
                  ),
                  title: Text(
                    game.hostName,
                    style: kid.style(
                      KidRole.dialog,
                      color: Colors.white,
                      size: 17,
                      forText: game.hostName,
                    ),
                  ),
                  subtitle: Text(_age(l10n, game.createdAt), style: muted),
                  trailing: ElevatedButton(
                    onPressed: busy ? null : () => onJoin(game),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF43B581),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(l10n.lobbyJoin),
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.white54,
              size: 40,
            ),
            Text(l10n.lobbyCannotConnect, style: muted),
            Text(
              '$err',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  static String _age(AppLocalizations l10n, DateTime createdAt) {
    final age = DateTime.now().difference(createdAt);
    return age.inMinutes < 1
        ? l10n.lobbyJustNow
        : l10n.lobbyMinutesAgo(age.inMinutes);
  }
}

class _DialogLabel extends StatelessWidget {
  final String text;

  const _DialogLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      ),
    );
  }
}

class _WifiHostDialog extends StatelessWidget {
  final String address;

  const _WifiHostDialog({required this.address});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: Row(
        children: [
          const Icon(Icons.wifi, color: Colors.greenAccent),
          const SizedBox(width: 8),
          Text(context.l10n.wifiHostTitle,
              style: const TextStyle(color: Colors.white)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.wifiShareAddress,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          SelectableText(
            address,
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 16),
          const CircularProgressIndicator(color: Colors.greenAccent),
          const SizedBox(height: 8),
          Text(
            context.l10n.wifiWaitingForGuest,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _WifiJoinDialog extends StatefulWidget {
  const _WifiJoinDialog();

  @override
  State<_WifiJoinDialog> createState() => _WifiJoinDialogState();
}

class _WifiJoinDialogState extends State<_WifiJoinDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: Row(
        children: [
          const Icon(Icons.wifi_find, color: Colors.greenAccent),
          const SizedBox(width: 8),
          Text(context.l10n.wifiJoinTitle,
              style: const TextStyle(color: Colors.white)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.wifiEnterHostAddress,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: '192.168.1.x:42069',
              hintStyle: TextStyle(color: Colors.grey.shade600),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.greenAccent),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: Text(context.l10n.connect),
        ),
      ],
    );
  }
}

/// Screen shown while waiting for an opponent to join.
class _WaitingScreen extends ConsumerStatefulWidget {
  final String gameId;
  final String playerName;

  const _WaitingScreen({
    required this.gameId,
    required this.playerName,
  });

  @override
  ConsumerState<_WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends ConsumerState<_WaitingScreen> {
  GameSession? _session;
  StreamSubscription<GameEvent>? _joinSub;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _setupSession(context.l10n.defaultOpponentName);
    }
  }

  Future<void> _setupSession(String opponentName) async {
    // Host is always white
    final session = GameSession.createOnlineSession(
      gameId: widget.gameId,
      localColor: PlayerColor.white,
      localPlayerName: widget.playerName,
      remotePlayerName: opponentName,
      client: Supabase.instance.client,
    );

    await session.start();
    _session = session;

    // Listen for opponent joining via broadcast
    _joinSub = session.transport.events.listen((event) {
      if (event is PlayerJoinedEvent && mounted) {
        // Opponent joined — attach session and update their name
        final notifier = ref.read(gameStateProvider.notifier);
        notifier.attachSession(session);
        notifier.updateRemotePlayerName(event.displayName);

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const GameScreen()),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _joinSub?.cancel();
    // Only dispose if we haven't handed the session to the provider
    if (ref.read(gameStateProvider.notifier).session != _session) {
      _session?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: Text(context.l10n.waitingTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              context.l10n.waitingGameId,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
            const SizedBox(height: 4),
            SelectableText(
              widget.gameId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.waitingForPlayer,
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}
