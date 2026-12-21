import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_pass/ol1n_pass.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/release_constants.dart';
import '../presentation/providers/store_providers.dart';
import 'store_catalog.dart';

/// Ol1n Pass in Archion: hands over everything Commander Edition does, next
/// to the game's own purchases. Builds without the RevenueCat keys have no
/// Pass at all: no SDK start, no button.
///
/// Archion already sells through RevenueCat, and the SDK can be configured
/// only once. With the Pass, the Pass package configures it under the Pass
/// ID shared by every Ol1n app, and [RevenueCatPurchaseService] only uses it.
class PassAccess {
  PassAccess._();

  static const _keychainGroup = String.fromEnvironment('PASS_KEYCHAIN_GROUP');
  static const _syncedKey = 'pass_purchases_synced_v1';

  static bool get available =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.iOS => ReleaseConstants.revenueCatAppleKey.isNotEmpty,
        TargetPlatform.android =>
          ReleaseConstants.revenueCatGoogleKey.isNotEmpty,
        _ => false,
      };

  /// Configures RevenueCat through the Pass package; the purchase service
  /// waits for this instead of configuring the SDK itself.
  ///
  /// Builds before the Pass ran under RevenueCat's anonymous ID. The first
  /// start under the Pass ID hands the store's receipts to RevenueCat once,
  /// so packs bought earlier stay owned without pressing Restore.
  static Future<void> configure(SharedPreferences prefs) =>
      _configured ??= _configure(prefs);
  static Future<void>? _configured;

  static Future<void> _configure(SharedPreferences prefs) async {
    await PassService.instance.init(const PassConfig(
      appSlug: 'orbitrontactics',
      revenueCatApiKeyIos: ReleaseConstants.revenueCatAppleKey,
      revenueCatApiKeyAndroid: ReleaseConstants.revenueCatGoogleKey,
      iosKeychainAccessGroup: _keychainGroup,
    ));
    if (prefs.getBool(_syncedKey) == true) return;
    try {
      await Purchases.syncPurchases();
      await prefs.setBool(_syncedKey, true);
    } catch (e) {
      // Offline: try again on the next start.
      debugPrint('Pass: purchase sync failed: $e');
    }
  }

  /// Wires the Pass into [notifier] when this build has one.
  static EntitlementsNotifier attach(EntitlementsNotifier notifier) {
    if (available) {
      final pass = PassService.instance;
      notifier.attachPass(pass.hasPass, restore: pass.restore);
    }
    return notifier;
  }

  static Future<void> showPaywall(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => Consumer(
          builder: (context, ref, _) {
            final commander = StoreCatalog.byId(StoreCatalog.commanderId)!;
            final owned = ref.watch(entitlementsProvider).commander;
            final price = ref
                .watch(storePricesProvider)
                .valueOrNull?[StoreCatalog.commanderId];
            return PassPaywall(
              appUnlock: owned || price == null
                  ? null
                  : PassAppUnlock(
                      title: commander.title,
                      price: price,
                      onBuy: () async {
                        await ref
                            .read(entitlementsProvider.notifier)
                            .buy(commander);
                      },
                    ),
              // Yearly is not sold, and link codes need pass-api.
              showYearly: false,
              showLinkCode: false,
            );
          },
        ),
      );
}

/// Opens the Pass paywall; nothing when the build has no Pass.
class PassButton extends StatelessWidget {
  const PassButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!PassAccess.available) return const SizedBox.shrink();
    return TextButton(
      onPressed: () => PassAccess.showPaywall(context),
      child: const Text(
        'OL1N PASS',
        style: TextStyle(
          color: Colors.amber,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
