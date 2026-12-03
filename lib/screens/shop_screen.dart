import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/coin_emoji.dart';
import '../widgets/geo_ui.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _auth = AuthService();
  bool _buying = false;

  Future<void> _buyMagnifier(int currentCoins) async {
    final loc = context.read<LanguageProvider>().loc;
    if (currentCoins < AuthService.magnifierCost) {
      _snack(loc.shopNotEnoughCoins, isError: true);
      return;
    }
    setState(() => _buying = true);
    final ok = await _auth.buyMagnifier();
    if (!mounted) return;
    setState(() => _buying = false);
    _snack(ok ? loc.shopMagnifierObtained : loc.shopNotEnoughCoins,
        isError: !ok);
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red[800] : Geo.bgCard,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
              color: isError ? Colors.red.withAlpha(60) : Geo.border)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: Geo.yellow,
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _auth.userStream(),
            builder: (ctx, snap) {
              final data       = snap.data?.data() ?? const <String, dynamic>{};
              final coins      = (data['coins']      as int?) ?? 0;
              final magnifiers = (data['magnifiers'] as int?) ?? 0;

              return Column(children: [
                GeoHeader(
                  title: loc.shopTitle,
                  subtitle: loc.shopSub,
                  emoji: '🛒',
                  accent: Geo.yellow,
                  actions: [
                    GeoChip(
                      leading: const CoinEmoji(size: 14),
                      label: '$coins', color: Geo.yellow),
                  ]),
                Expanded(child: !snap.hasData
                    ? const Center(child: CircularProgressIndicator(
                        color: Geo.yellow))
                    : Center(child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            GeoAppear(child: _WalletCard(
                                coins: coins, magnifiers: magnifiers,
                                coinsLabel: loc.shopCoins,
                                hint: loc.shopCoinsHint)),
                            const SizedBox(height: 22),
                            GeoSectionTitle(loc.shopItems,
                                color: Geo.yellow),
                            GeoAppear(index: 1, child: _MagnifierOffer(
                              name:        loc.shopMagnifierName,
                              description: loc.shopMagnifierDesc,
                              owned:       magnifiers,
                              ownedLabel:  loc.shopOwned,
                              canAfford:   coins >= AuthService.magnifierCost,
                              buying:      _buying,
                              buyLabel:    loc.shopBuy,
                              buyingLabel: loc.shopBuying,
                              noCoinsLabel: loc.shopNoCoins,
                              onBuy: () => _buyMagnifier(coins))),
                            const SizedBox(height: 22),
                            GeoSectionTitle(loc.shopComingSoon,
                                color: Colors.white38),
                            GeoAppear(index: 2, child: _ComingSoon(
                                emoji: '⏱️', name: loc.shopTimeName,
                                description: loc.shopTimeDesc)),
                            const SizedBox(height: 10),
                            GeoAppear(index: 3, child: _ComingSoon(
                                emoji: '💡', name: loc.shopHintName,
                                description: loc.shopHintDesc)),
                            const SizedBox(height: 10),
                            GeoAppear(index: 4, child: _ComingSoon(
                                emoji: '🔀', name: loc.shopShuffleName,
                                description: loc.shopShuffleDesc)),
                          ]),
                      ))),
              ]);
            }),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _WalletCard extends StatelessWidget {
  final int coins, magnifiers;
  final String coinsLabel, hint;
  const _WalletCard({required this.coins, required this.magnifiers,
      required this.coinsLabel, required this.hint});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
          colors: [Color(0xFF5A4300), Color(0xFF2A2000), Geo.bgCard],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      border: Border.all(color: Geo.yellow.withAlpha(110), width: 1.4),
      boxShadow: [BoxShadow(color: Geo.yellow.withAlpha(35), blurRadius: 20)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(context.watch<LanguageProvider>().loc.yourBackpack,
            style: const TextStyle(color: Geo.yellow,
            fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
        const Spacer(),
        Icon(Icons.backpack_rounded, color: Geo.yellow.withAlpha(160),
            size: 18),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        const CoinEmoji(size: 34),
        const SizedBox(width: 10),
        Text('$coins', style: const TextStyle(color: Colors.white,
            fontSize: 34, fontWeight: FontWeight.w900, height: 1)),
        const SizedBox(width: 6),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(coinsLabel, style: TextStyle(
              color: Colors.white.withAlpha(140), fontSize: 13))),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Geo.accentL.withAlpha(25),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Geo.accentL.withAlpha(90))),
          child: Text('🔍 $magnifiers', style: const TextStyle(
              color: Geo.accentL, fontSize: 16,
              fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 12),
      Text(hint, style: TextStyle(
          color: Colors.white.withAlpha(130), fontSize: 12)),
    ]));
}

class _MagnifierOffer extends StatelessWidget {
  final String name, description, ownedLabel;
  final String buyLabel, buyingLabel, noCoinsLabel;
  final int owned;
  final bool canAfford, buying;
  final VoidCallback onBuy;
  const _MagnifierOffer({
    required this.name, required this.description, required this.owned,
    required this.ownedLabel, required this.canAfford, required this.buying,
    required this.buyLabel, required this.buyingLabel,
    required this.noCoinsLabel, required this.onBuy,
  });

  @override
  Widget build(BuildContext context) => GeoCard(
    accent: Geo.accentL,
    padding: const EdgeInsets.all(18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
                colors: [Geo.accentL.withAlpha(90), Geo.accentD.withAlpha(60)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: Geo.accentL.withAlpha(140))),
          child: const Center(child: Text('🔍',
              style: TextStyle(fontSize: 32)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(color: Colors.white,
                fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('$ownedLabel: $owned', style: const TextStyle(
                color: Geo.accentL, fontSize: 12,
                fontWeight: FontWeight.bold)),
          ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: (canAfford ? Geo.yellow : Colors.redAccent).withAlpha(22),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: (canAfford ? Geo.yellow
                : Colors.redAccent).withAlpha(90))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const CoinEmoji(size: 15),
            const SizedBox(width: 4),
            Text('${AuthService.magnifierCost}', style: TextStyle(
                color: canAfford ? Geo.yellow : Colors.red[300],
                fontWeight: FontWeight.w900, fontSize: 16)),
          ])),
      ]),
      const SizedBox(height: 12),
      Text(description, style: TextStyle(
          color: Colors.white.withAlpha(140), fontSize: 12.5, height: 1.4)),
      const SizedBox(height: 16),
      GeoButton(
        label: buying ? buyingLabel : canAfford ? buyLabel : noCoinsLabel,
        icon: Icons.shopping_cart_rounded,
        loading: buying,
        onPressed: canAfford ? onBuy : null,
        height: 48),
    ]));
}

class _ComingSoon extends StatelessWidget {
  final String emoji, name, description;
  const _ComingSoon(
      {required this.emoji, required this.name, required this.description});

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 0.6,
    child: GeoCard(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Geo.border)),
          child: Center(child: Text(emoji,
              style: const TextStyle(fontSize: 23)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(color: Colors.white70,
                fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 3),
            Text(description, style: const TextStyle(
                color: Colors.white38, fontSize: 11.5)),
          ])),
        const Icon(Icons.lock_clock_rounded, color: Colors.white30, size: 20),
      ])));
}