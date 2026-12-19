// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Archion';

  @override
  String get defaultPlayerName => 'Player';

  @override
  String get defaultHostName => 'Host';

  @override
  String get defaultGuestName => 'Guest';

  @override
  String get defaultOpponentName => 'Opponent';

  @override
  String get cancel => 'Cancel';

  @override
  String get leave => 'Leave';

  @override
  String get back => 'Back';

  @override
  String get newGame => 'New Game';

  @override
  String get start => 'Start';

  @override
  String get join => 'Join';

  @override
  String get connect => 'Connect';

  @override
  String get howToPlayTooltip => 'How to play';

  @override
  String get comcenterTooltip => 'Comcenter';

  @override
  String credits(int credits) {
    return '$credits cr';
  }

  @override
  String creditsReward(int credits) {
    return '+$credits cr';
  }

  @override
  String get unitPawn => 'Pawn';

  @override
  String get unitRook => 'Rook';

  @override
  String get unitKnight => 'Knight';

  @override
  String get unitBishop => 'Bishop';

  @override
  String get unitQueen => 'Queen';

  @override
  String get unitKing => 'King';

  @override
  String get lobbyYourName => 'Your name';

  @override
  String get lobbySinglePlayer => 'Single Player';

  @override
  String get lobbyBoard => 'Board';

  @override
  String get lobbyBoardClassic => 'Classic';

  @override
  String get lobbyBoardHex => 'Hex';

  @override
  String get lobbyBoardHint => 'For single player and local games';

  @override
  String get lobbyCreateGame => 'Create Game';

  @override
  String get lobbyLocalGame => 'Local Game';

  @override
  String get lobbyHostWifi => 'Host WiFi';

  @override
  String get lobbyJoinWifi => 'Join WiFi';

  @override
  String get lobbyOpenGames => 'Open Games';

  @override
  String get lobbyNoOpenGames => 'No open games.\nCreate one to start!';

  @override
  String get lobbyShowOpenGames => 'Show open games';

  @override
  String get lobbyJustNow => 'just now';

  @override
  String lobbyMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String get lobbyCannotConnect => 'Cannot connect to server';

  @override
  String errorCreatingGame(String error) {
    return 'Error creating game: $error';
  }

  @override
  String errorJoiningGame(String error) {
    return 'Error joining game: $error';
  }

  @override
  String get gameNotOpen => 'That game is no longer open';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String fleetRecord(int wins, int losses) {
    return '${wins}W / ${losses}L';
  }

  @override
  String get wifiHostTitle => 'WiFi Host';

  @override
  String get wifiShareAddress => 'Share this address with your opponent:';

  @override
  String get wifiJoinTitle => 'Join WiFi Game';

  @override
  String get waitingForPlayer => 'Waiting for another player to join...';

  @override
  String get leaveGameTooltip => 'Leave Game';

  @override
  String get leaveGameTitle => 'Leave Game?';

  @override
  String get leaveGameBody => 'Your opponent will be able to claim victory.';

  @override
  String get powerFieldsLabel => 'Power Fields:';

  @override
  String powerFieldsNeed(int total) {
    return '(need $total)';
  }

  @override
  String get opponentDisconnected => 'Opponent Disconnected';

  @override
  String get opponentLeftBody => 'Your opponent has left the game.';

  @override
  String get claimVictory => 'Claim Victory';

  @override
  String get victoryInfiltration => 'Pawn Infiltration!';

  @override
  String get victoryAbandonment => 'Opponent Abandoned!';

  @override
  String get yourShield => 'YOUR SHIELD';

  @override
  String get battleTitle => 'BATTLE';

  @override
  String get soundOn => 'Sound on';

  @override
  String get soundOff => 'Sound off';

  @override
  String get battleVictory => 'VICTORY!';

  @override
  String get battleDefeated => 'DEFEATED';

  @override
  String newManeuvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'NEW MANEUVERS',
      one: 'NEW MANEUVER',
    );
    return '$_temp0';
  }

  @override
  String get tapToContinue => 'Tap to continue';

  @override
  String get controlsHint =>
      'Drag across your half to dodge, forward to climb, back to dive. Hit the enemy at its own altitude. Draw a gesture on the pad to fly a maneuver.';

  @override
  String get comcenterTitle => 'COMCENTER';

  @override
  String get tabStore => 'STORE';

  @override
  String yourFleet(String name) {
    return 'Your fleet: $name';
  }

  @override
  String get upgradeHint => 'Upgrade your units to gain advantage in battle';

  @override
  String armedCount(int armed, int slots) {
    return 'ARMED $armed/$slots';
  }

  @override
  String battlesWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count battles won',
      one: '1 battle won',
    );
    return '$_temp0';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statDamage => 'DMG';

  @override
  String get upgradeMax => 'MAX';

  @override
  String upgradeCost(int cost) {
    return '${cost}cr';
  }

  @override
  String get maxLevel => 'MAX LEVEL';

  @override
  String maneuverStats(int energy, String seconds) {
    return '$energy energy · $seconds s';
  }

  @override
  String get maneuverMirrors => 'mirrors';

  @override
  String trainPrice(int price) {
    return 'TRAIN $price';
  }

  @override
  String get tierStarter => 'START';

  @override
  String get tierBasic => 'BASIC';

  @override
  String get tierAdvanced => 'ADVANCED';

  @override
  String get tierSignature => 'SIGNATURE';

  @override
  String get tierPack => 'PACK';

  @override
  String get maneuverArmed => 'ARMED';

  @override
  String get maneuverArm => 'ARM';

  @override
  String get maneuverPadFull => 'PAD FULL';

  @override
  String unlockWins(int won, int needed) {
    return 'Win $won/$needed battles';
  }

  @override
  String unlockPack(String pack) {
    return 'In the $pack';
  }

  @override
  String get unlockStarter => 'From the start';

  @override
  String buyCredits(int price) {
    return 'BUY $price';
  }

  @override
  String get getPack => 'GET PACK';

  @override
  String get storeIntro =>
      'The whole game is free. These change how it looks, not who wins.';

  @override
  String get storeUnavailable => 'The store is not available on this build.';

  @override
  String get storeUnavailableShort =>
      'The store is not available on this build';

  @override
  String get restorePurchases => 'RESTORE PURCHASES';

  @override
  String get restoring => 'RESTORING…';

  @override
  String get restoreFailed => 'The store could not be reached';

  @override
  String get restoreNone => 'No earlier purchases on this account';

  @override
  String restoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count purchases',
      one: 'Restored 1 purchase',
    );
    return '$_temp0';
  }

  @override
  String get battleMusic => 'BATTLE MUSIC';

  @override
  String get musicStandard => 'Standard';

  @override
  String get listen => 'LISTEN';

  @override
  String get owned => 'OWNED';

  @override
  String get storeNotAvailableButton => 'STORE NOT AVAILABLE';

  @override
  String get notInStoreYet => 'NOT IN THE STORE YET';

  @override
  String buyPrice(String price) {
    return 'BUY $price';
  }

  @override
  String purchaseDone(String item) {
    return '$item is yours';
  }

  @override
  String purchasePending(String item) {
    return 'Waiting for the payment; $item arrives once it clears';
  }

  @override
  String get itemCommanderTitle => 'Commander Edition';

  @override
  String get itemCommanderDescription =>
      'Every premium world, fleet, maneuver pack and music pack, and everything added to the store later.';

  @override
  String get itemFleetDescription =>
      'Ship art for all six units, white and black, flown in the Space world. Looks only: it flies like any other fleet.';

  @override
  String get itemWorldDescription =>
      'Both armies of this world, on the board and in the arena. Looks only: they fight like any other world.';

  @override
  String itemMusicTitle(String name) {
    return '$name music';
  }

  @override
  String get itemMusicDescription =>
      'Every battle theme again as 8-bit chiptune, from the pawn\'s quick synth line to the king\'s march.';

  @override
  String get howToPlayTitle => 'HOW TO PLAY';

  @override
  String get skip => 'SKIP';

  @override
  String get next => 'NEXT';

  @override
  String get letsPlay => 'LET\'S PLAY';

  @override
  String get rulesWinTitle => 'Three ways to win';

  @override
  String get rulesWin1 => 'Hold all five power fields at the end of your turn.';

  @override
  String get rulesWin2 => 'Capture both the enemy\'s King and Queen.';

  @override
  String get rulesWin3 => 'Get a Pawn to the enemy\'s back rank.';

  @override
  String get rulesWin4 =>
      'Lose your King or Queen and the other becomes the Last Warrior: it moves one square in any direction.';

  @override
  String get rulesPiecesTitle => 'Pieces move their own way';

  @override
  String get rulesPieces1 =>
      'Pawn: sideways and back to move, diagonally forward to move or capture. Never straight ahead.';

  @override
  String get rulesPieces2 =>
      'Rook: up to 4 squares straight. Bishop: up to 3 diagonally, or snipe 3 squares straight ahead over anything.';

  @override
  String get rulesPieces3 =>
      'Knight: an L forward or sideways, only a low L back, blocked by a Rook right in front.';

  @override
  String get rulesPieces4 =>
      'Queen: 4 diagonally, 2 straight. King: 4 straight, 2 diagonally.';

  @override
  String get rulesPieces5 =>
      'Tap a piece to see where it can go. A red ! means it can be taken.';

  @override
  String get rulesBattleTitle => 'Every capture is a battle';

  @override
  String get rulesBattle1 =>
      'The two pieces fight it out in the arena: as ships in Space, as themselves in the other worlds. The winner keeps the square.';

  @override
  String get rulesBattle2 =>
      'Drag across your half to dodge, forward to climb, back to dive.';

  @override
  String get rulesBattle3 =>
      'An attack only hits a unit at about its own altitude, so to hit the enemy you have to go where it can hit you.';

  @override
  String get rulesBattle4 =>
      'Raise the shield when fire is coming and you cannot get away.';

  @override
  String get rulesMeleeTitle => 'Up close, and both at once';

  @override
  String get rulesFleetTitle => 'Maneuvers and upgrades';

  @override
  String get rulesFleet1 =>
      'Draw a gesture on the pad and your unit performs a maneuver on its own. Each costs energy, which recharges during the battle.';

  @override
  String get rulesFleet2 =>
      'Single player battles earn credits. Spend them in the Comcenter on upgrades and new maneuvers.';

  @override
  String get rulesFleet3 =>
      'The whole game is free. The store only sells new looks (worlds, fleets, music) and maneuver packs.';

  @override
  String get worldTab => 'WORLD';

  @override
  String get worldTitle => 'World';

  @override
  String get worldHint =>
      'The world sets the pieces on the board and the units that fight in the arena, in every game mode.';

  @override
  String get worldFleetHint =>
      'The ships that fight for you in the Space world.';

  @override
  String get worldChange => 'Change';

  @override
  String get classicMarks => 'Classic marks';

  @override
  String get classicMarksHint => 'Show a small chess symbol on each figure.';

  @override
  String get pieceSkinClassic => 'Space';

  @override
  String get pieceSkinClassicWhite => 'White';

  @override
  String get pieceSkinClassicBlack => 'Black';

  @override
  String get pieceSkinHeavenHell => 'Heaven × Hell';

  @override
  String get pieceSkinHeavenHellWhite => 'Heaven';

  @override
  String get pieceSkinHeavenHellBlack => 'Hell';

  @override
  String get pieceSkinRomeCarthage => 'Rome × Carthage';

  @override
  String get pieceSkinRomeCarthageWhite => 'Rome';

  @override
  String get pieceSkinRomeCarthageBlack => 'Carthage';

  @override
  String get pieceSkinKnightsOrcs => 'Knights × Orcs';

  @override
  String get pieceSkinKnightsOrcsWhite => 'Knights';

  @override
  String get pieceSkinKnightsOrcsBlack => 'Orcs';

  @override
  String get pieceSkinOlympusTitans => 'Olympus × Titans';

  @override
  String get pieceSkinOlympusTitansWhite => 'Olympus';

  @override
  String get pieceSkinOlympusTitansBlack => 'Titans';

  @override
  String get pieceSkinSamuraiYokai => 'Samurai × Yōkai';

  @override
  String get pieceSkinSamuraiYokaiWhite => 'Samurai';

  @override
  String get pieceSkinSamuraiYokaiBlack => 'Yōkai';

  @override
  String get pieceSkinHussitesCrusaders => 'Hussites × Crusaders';

  @override
  String get pieceSkinHussitesCrusadersWhite => 'Hussites';

  @override
  String get pieceSkinHussitesCrusadersBlack => 'Crusaders';

  @override
  String get pieceSkinAsgardRagnarok => 'Asgard × Ragnarök';

  @override
  String get pieceSkinAsgardRagnarokWhite => 'Asgard';

  @override
  String get pieceSkinAsgardRagnarokBlack => 'Ragnarök';

  @override
  String get pieceSkinBogatyrsKoschei => 'Bogatyrs × Koschei';

  @override
  String get pieceSkinBogatyrsKoscheiWhite => 'Bogatyrs';

  @override
  String get pieceSkinBogatyrsKoscheiBlack => 'Koschei';

  @override
  String get pieceSkinCamelotMorgana => 'Round Table × Morgana';

  @override
  String get pieceSkinCamelotMorganaWhite => 'Round Table';

  @override
  String get pieceSkinCamelotMorganaBlack => 'Morgana';

  @override
  String get pieceSkinDwarvesDragons => 'Dwarves × Dragons';

  @override
  String get pieceSkinDwarvesDragonsWhite => 'Dwarves';

  @override
  String get pieceSkinDwarvesDragonsBlack => 'Dragons';

  @override
  String get pieceSkinEgyptAssyria => 'Egypt × Assyria';

  @override
  String get pieceSkinEgyptAssyriaWhite => 'Egypt';

  @override
  String get pieceSkinEgyptAssyriaBlack => 'Assyria';

  @override
  String get pieceSkinElvesGoblins => 'Elves × Goblins';

  @override
  String get pieceSkinElvesGoblinsWhite => 'Elves';

  @override
  String get pieceSkinElvesGoblinsBlack => 'Goblins';

  @override
  String get pieceSkinHorusSeth => 'Horus × Seth';

  @override
  String get pieceSkinHorusSethWhite => 'Horus';

  @override
  String get pieceSkinHorusSethBlack => 'Seth';

  @override
  String get pieceSkinLivingUndead => 'Living × Undead';

  @override
  String get pieceSkinLivingUndeadWhite => 'Living';

  @override
  String get pieceSkinLivingUndeadBlack => 'Undead';

  @override
  String get pieceSkinVampiresWerewolves => 'Vampires × Werewolves';

  @override
  String get pieceSkinVampiresWerewolvesWhite => 'Vampires';

  @override
  String get pieceSkinVampiresWerewolvesBlack => 'Werewolves';

  @override
  String get pieceSkinWhiteBlackMagic => 'White Magic × Black Magic';

  @override
  String get pieceSkinWhiteBlackMagicWhite => 'White Magic';

  @override
  String get pieceSkinWhiteBlackMagicBlack => 'Black Magic';

  @override
  String creditsAmount(int credits) {
    return '$credits cr';
  }

  @override
  String get lobbyWifiHint => 'WiFi mode includes realtime battle arena';

  @override
  String get lobbyJoin => 'Join';

  @override
  String errorWifiHost(String error) {
    return 'WiFi host error: $error';
  }

  @override
  String errorWifiJoin(String error) {
    return 'WiFi join error: $error';
  }

  @override
  String get singlePlayerDifficulty => 'Difficulty';

  @override
  String get singlePlayerAiFleets => 'AI opponents';

  @override
  String get singlePlayerYourSide => 'Your side';

  @override
  String get singlePlayerYouMoveFirst => 'You move first';

  @override
  String get singlePlayerAiMovesFirst => 'The AI moves first';

  @override
  String aiPlayerName(String difficulty) {
    return 'Archion AI · $difficulty';
  }

  @override
  String get wifiWaitingForGuest => 'Waiting for guest to connect...';

  @override
  String get wifiEnterHostAddress => 'Enter the host\'s IP address:';

  @override
  String get waitingTitle => 'Waiting for opponent';

  @override
  String get waitingGameId => 'Game ID:';

  @override
  String get turnBadge => 'TURN';

  @override
  String get thinkingBadge => 'THINKING…';

  @override
  String sideWins(String side) {
    return '$side Wins!';
  }

  @override
  String get victoryPowerFieldDomination => 'Power Field Domination!';

  @override
  String get victoryRoyalElimination => 'Royal Elimination!';

  @override
  String get battleSuddenDeath => 'SUDDEN DEATH';

  @override
  String battleElapsed(String seconds) {
    return '${seconds}s';
  }

  @override
  String sideShield(String side) {
    return '$side SHIELD';
  }

  @override
  String unitSurvives(String side) {
    return '$side unit survives';
  }

  @override
  String get unitsTab => 'UNITS';

  @override
  String get maneuversTab => 'MANEUVERS';

  @override
  String get upgradeMaxLevel => 'MAX LEVEL';

  @override
  String maneuverLevel(int level) {
    return 'L$level';
  }

  @override
  String maneuverTrain(int price) {
    return 'TRAIN $price';
  }

  @override
  String get pieceTypePawn => 'Pawn';

  @override
  String get pieceTypeRook => 'Rook';

  @override
  String get pieceTypeKnight => 'Knight';

  @override
  String get pieceTypeBishop => 'Bishop';

  @override
  String get pieceTypeQueen => 'Queen';

  @override
  String get pieceTypeKing => 'King';

  @override
  String get fleetVanguard => 'Archion Vanguard';

  @override
  String get fleetSolarCrusade => 'Solar Crusade';

  @override
  String get fleetVoidHive => 'Void Hive';

  @override
  String get fleetNeonRunners => 'Neon Runners';

  @override
  String get fleetIronArmada => 'Iron Armada';

  @override
  String get fleetCrystalChoir => 'Crystal Choir';

  @override
  String get fleetRoninBlades => 'Ronin Blades';

  @override
  String get fleetAtomicAge => 'Atomic Age';

  @override
  String get fleetAbyssalTide => 'Abyssal Tide';

  @override
  String get fleetStarNomads => 'Star Nomads';

  @override
  String get rulesBattle5 =>
      'Among figures, pawns, knights, rooks and kings fight up close: a wind-up, a lunge and the blow. A raised shield blocks the blow and staggers the striker. Bishops and queens keep shooting.';

  @override
  String get rulesBattle6 =>
      'When both units fall at the same moment, both pieces leave the board.';

  @override
  String get battleMutualDestruction => 'BOTH FALL';

  @override
  String get battleMutualDestructionDetail =>
      'Both pieces leave the board. A draw earns no credits.';

  @override
  String get statMelee => 'MELEE';

  @override
  String get statRanged => 'RANGED';

  @override
  String get maneuverFamilyLeap => 'Leap';

  @override
  String get maneuverFamilyTumble => 'Tumble';

  @override
  String get maneuverFamilyFlurry => 'Flurry';

  @override
  String get lobbyRateApp => 'Rate the app';
}
