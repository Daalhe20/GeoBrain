import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_category.dart';
import '../services/auth_service.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../widgets/coin_emoji.dart';
import '../widgets/geo_ui.dart';
import 'map_screen.dart';
import 'rankings_screen.dart';
import 'shop_screen.dart';

/// Selector de categorías de puzzles.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _auth.migrateUserFields();
  }

  void _openCategory(GameCategory cat) =>
      Navigator.push(context, PageRouteBuilder(
        pageBuilder: (_, a, __) => MapScreen(category: cat),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ));

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _auth.userStream(),
            builder: (ctx, snap) {
              final d = snap.data?.data() ?? const <String, dynamic>{};
              final coins = (d['coins']      as int?) ?? 0;
              final mags  = (d['magnifiers'] as int?) ?? 0;

              return Column(children: [
                GeoHeader(
                  title: loc.menuPuzzles,
                  subtitle: loc.menuPuzzlesSub,
                  emoji: '🧩',
                  actions: [
                    GeoChip(
                      leading: const CoinEmoji(size: 13),
                      label: '$coins', color: Geo.yellow,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const ShopScreen()))),
                    const SizedBox(width: 6),
                    GeoChip.emoji('🔍', '$mags', Geo.accentL),
                    const SizedBox(width: 6),
                    GeoIconButton(
                      icon: Icons.emoji_events_rounded,
                      color: Geo.yellow,
                      tooltip: loc.rankings,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const RankingsScreen()))),
                  ]),
                Expanded(child: Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      GeoSectionTitle(loc.yourCollections),
                      for (int i = 0; i < GameCategory.values.length; i++) ...[
                        GeoAppear(
                          index: i,
                          child: _CategoryCard(
                            category: GameCategory.values[i],
                            data: d,
                            onTap: () =>
                                _openCategory(GameCategory.values[i]))),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 6),
                      GeoAppear(
                        index: GameCategory.values.length,
                        child: GeoCard(
                          child: Row(children: [
                            const Text('💡', style: TextStyle(fontSize: 26)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(
                              loc.magnifierTip,
                              style: TextStyle(
                                  color: Colors.white.withAlpha(160),
                                  fontSize: 12.5, height: 1.4))),
                          ]))),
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
//  Tarjeta de categoría con el progreso del jugador
// ─────────────────────────────────────────────────────────────────────────────
class _CategoryCard extends StatelessWidget {
  final GameCategory category;
  final Map<String, dynamic> data;
  final VoidCallback onTap;
  const _CategoryCard({
      required this.category, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cat   = category;
    final level = (data[cat.levelKey] as int?) ?? 1;
    final stars = (data[cat.totalKey] as int?) ?? 0;
    final map   = (data[cat.starsKey] as Map?) ?? const {};
    final done  = map.values.where((v) => ((v as int?) ?? 0) > 0).length;

    final loc   = context.watch<LanguageProvider>().loc;
    final raw   = CategoryPhotos.getLevelName(cat, level);
    final name  = raw == null ? null : loc.animalName(raw);

    return GeoPressable(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
              colors: cat.gradient,
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(color: Colors.white.withAlpha(45)),
          boxShadow: [
            BoxShadow(color: cat.accentColor.withAlpha(70),
                blurRadius: 18, offset: const Offset(0, 7)),
          ]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            Positioned(right: -20, top: -26, child: Opacity(
                opacity: 0.15,
                child: Text(cat.emoji,
                    style: const TextStyle(fontSize: 130)))),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(30),
                        border: Border.all(
                            color: Colors.white.withAlpha(80), width: 1.5)),
                      child: Center(child: Text(cat.emoji,
                          style: const TextStyle(fontSize: 30)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat.label(loc),
                            style: const TextStyle(color: Colors.white,
                                fontSize: 21, fontWeight: FontWeight.w900)),
                        Text(cat.labelSub(loc), style: TextStyle(
                            color: Colors.white.withAlpha(200),
                            fontSize: 12.5)),
                      ])),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    _miniStat(Icons.flag_rounded, '$done/100', loc.levelsWord),
                    const SizedBox(width: 10),
                    _miniStat(Icons.star_rounded, '$stars/500', loc.starsWord),
                  ]),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: done / 100,
                      minHeight: 7,
                      backgroundColor: Colors.black.withAlpha(60),
                      valueColor:
                          const AlwaysStoppedAnimation(Colors.white))),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(55),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withAlpha(50))),
                    child: Row(children: [
                      const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 22),
                      const SizedBox(width: 6),
                      Expanded(child: Text(
                        name != null
                            ? '${loc.continueLevel(level)} · $name'
                            : loc.continueLevel(level),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 14, fontWeight: FontWeight.w800))),
                      const Icon(Icons.map_rounded,
                          color: Colors.white70, size: 18),
                    ])),
                ])),
          ])),
      ),
    );
  }

  Widget _miniStat(IconData icon, String value, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withAlpha(50),
      borderRadius: BorderRadius.circular(12)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white, size: 15),
      const SizedBox(width: 5),
      Text(value, style: const TextStyle(color: Colors.white,
          fontSize: 13, fontWeight: FontWeight.w900)),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: Colors.white.withAlpha(170),
          fontSize: 11)),
    ]));
}