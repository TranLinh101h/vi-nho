import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../l10n/localization.dart';
import '../../app/design.dart';
import '../../core/data/database.dart';
import '../../core/format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/providers.dart';
import '../mascot/zodiac_mascot.dart';
import '../mascot/zodiac_theme.dart';
import '../mascot/mood.dart';

const kEnableMockTip = true;

enum Tip {
  coffee('tip_coffee', '☕', 25000),
  pate('tip_pate', '🥫', 59000),
  bigPack('tip_big_pack', '🦴', 129000);

  const Tip(this.id, this.emoji, this.price);
  final String id;
  final String emoji;
  final int price;

  String title(AppLocalizations strings) => switch (this) {
    coffee => strings.tipCoffee,
    pate => strings.tipPate,
    bigPack => strings.tipPack,
  };

  String subtitle(AppLocalizations strings) => switch (this) {
    coffee => strings.tipCoffeeDetail,
    pate => strings.tipPateDetail,
    bigPack => strings.tipPackDetail,
  };
}

enum TipError {
  stream,
  unavailable,
  products,
  connection,
  test,
  checkout,
  verification,
  payment,
  recording;

  String message(AppLocalizations strings) => switch (this) {
    stream => strings.tipStreamError,
    unavailable => strings.tipUnavailable,
    products => strings.tipProductsError,
    connection => strings.tipConnectError,
    test => strings.tipTestError,
    checkout => strings.tipCheckoutError,
    verification => strings.tipVerifyError,
    payment => strings.tipPaymentError,
    recording => strings.tipRecordError,
  };
}

class TipStore extends ChangeNotifier {
  TipStore(this.db) {
    if (!mock) {
      _subscription = _billing.purchaseStream.listen(
        (items) => unawaited(_handle(items)),
        onError: (Object error) => _update(error: TipError.stream),
      );
    }
  }

  static const mock = kDebugMode && kEnableMockTip;
  final SoCunDatabase db;
  final _billing = InAppPurchase.instance;
  final Map<String, ProductDetails> _products = {};
  final Set<String> _shownPurchases = {};
  final Set<String> _processingPurchases = {};
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool _disposed = false;
  bool loading = false;
  String? activeId;
  TipError? error;
  int successes = 0;

  String? priceFor(Tip tip) =>
      mock ? money(tip.price) : _products[tip.id]?.price;

  Future<void> load() async {
    if (mock || loading || _disposed) return;
    loading = true;
    _update();
    try {
      final available = await _billing.isAvailable();
      if (!available) {
        error = TipError.unavailable;
        return;
      }
      final result = await _billing.queryProductDetails(
        Tip.values.map((tip) => tip.id).toSet(),
      );
      _products
        ..clear()
        ..addEntries(
          result.productDetails.map((product) => MapEntry(product.id, product)),
        );
      error = result.error != null || _products.isEmpty
          ? TipError.products
          : null;
    } catch (_) {
      error = TipError.connection;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<void> buy(Tip tip) async {
    if (activeId != null) return;
    activeId = tip.id;
    _update();
    if (mock) {
      try {
        await db.saveSettings(
          const AppSettingsCompanion(hasTippedSupporter: Value(true)),
        );
        successes++;
      } catch (_) {
        error = TipError.test;
      } finally {
        activeId = null;
        _notify();
      }
      return;
    }
    final product = _products[tip.id];
    try {
      if (product == null ||
          !await _billing.buyConsumable(
            purchaseParam: PurchaseParam(productDetails: product),
            autoConsume: true,
          )) {
        activeId = null;
        _update(error: TipError.checkout);
      }
    } catch (_) {
      activeId = null;
      _update(error: TipError.checkout);
    }
  }

  Future<void> _handle(List<PurchaseDetails> items) async {
    for (final item in items) {
      if (!Tip.values.any((tip) => tip.id == item.productID)) continue;
      switch (item.status) {
        case PurchaseStatus.pending:
          activeId ??= item.productID;
          _update();
        case PurchaseStatus.canceled:
        case PurchaseStatus.error:
          if (activeId == item.productID) activeId = null;
          if (item.pendingCompletePurchase) {
            try {
              await _billing.completePurchase(item);
            } catch (_) {
              _update(error: TipError.verification);
              continue;
            }
          }
          _update(
            error: item.status == PurchaseStatus.error
                ? TipError.payment
                : null,
          );
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final key =
              item.purchaseID ?? item.verificationData.serverVerificationData;
          if (!_processingPurchases.add(key)) continue;
          try {
            await db.saveSettings(
              const AppSettingsCompanion(hasTippedSupporter: Value(true)),
            );
            if (item.pendingCompletePurchase) {
              await _billing.completePurchase(item);
            }
            if (_shownPurchases.add(key)) successes++;
            if (activeId == item.productID) activeId = null;
            _update();
          } catch (_) {
            if (activeId == item.productID) activeId = null;
            _update(error: TipError.recording);
          } finally {
            _processingPurchases.remove(key);
          }
      }
    }
  }

  void _update({TipError? error}) {
    this.error = error;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

Future<void> showTipThanks(BuildContext context, ZodiacTheme zodiac) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.tipThanks, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZodiacMascot(
              zodiac: zodiac,
              animated: true,
              mood: MascotMood.happyWelcome,
              thanks: true,
              size: 135,
            ),
            SizedBox(height: 10),
            Text(context.l10n.tipWish, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );

class TipPage extends ConsumerStatefulWidget {
  const TipPage({super.key, required this.store});
  final TipStore store;
  @override
  ConsumerState<TipPage> createState() => _TipPageState();
}

class _TipPageState extends ConsumerState<TipPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.store.load());
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      final zodiac = ZodiacThemeRegistry.byId(
        ref.watch(settingsProvider).value?.zodiacId,
      );
      return PageList(
        children: [
          Center(
            child: ZodiacMascot(
              zodiac: zodiac,
              animated: true,
              mood: MascotMood.happyWelcome,
              thanks: true,
              size: 131,
            ),
          ),
          Text(
            context.l10n.tipFree,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            context.l10n.tipIntro,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 13),
          ),
          if (TipStore.mock)
            Center(child: BadgeText(context.l10n.testTip, color: sage)),
          if (store.loading || store.activeId != null)
            const LinearProgressIndicator(),
          if (store.error case final error?)
            Panel(
              color: peach,
              child: Row(
                children: [
                  Expanded(child: Text(error.message(context.l10n))),
                  TextButton(
                    onPressed: store.loading ? null : store.load,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          for (final tip in Tip.values)
            Panel(
              padding: const EdgeInsets.all(6),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: Text(tip.emoji, style: const TextStyle(fontSize: 24)),
                title: Text(
                  tip.title(context.l10n),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  tip.subtitle(context.l10n),
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                trailing: Text(
                  store.priceFor(tip) ?? '—',
                  style: figures.copyWith(color: terra, fontSize: 12),
                ),
                enabled:
                    !store.loading &&
                    store.activeId == null &&
                    store.priceFor(tip) != null,
                onTap: () => store.buy(tip),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.later),
          ),
        ],
      );
    },
  );
}
