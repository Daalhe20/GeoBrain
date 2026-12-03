import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_category.dart';
import '../screens/trivia_screen.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/geo_ui.dart';

class RankingsScreen extends StatefulWidget {
  final GameCategory? category;
  const RankingsScreen({super.key, this.category});
  @override State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen>
    with SingleTickerProviderStateMixin {
  final _auth = AuthService();
  late TabController _tabCtrl;
  late List<Future<List<Map<String, dynamic>>>> _futures;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
        length: 14, vsync: this,
        initialIndex: widget.category == GameCategory.animals ? 2 : 0);
    _futures = [
      _auth.getDailyRankings(),
      _auth.getGlobalRankings(),
      _auth.getRankings(category: GameCategory.animals),
      _auth.getTriviaRankings(TriviaMode.flags),
      _auth.getTriviaRankings(TriviaMode.capitals),
      _auth.getWorldleRankings(),
      _auth.getWorldMarketRankings(),
      _auth.getRecordRankings(RecordKeys.reverseFlags),
      _auth.getRecordRankings(RecordKeys.trueFalse),
      _auth.getRecordRankings(RecordKeys.order),
      _auth.getRecordRankings(RecordKeys.neighbors),
      _auth.getRecordRankings(RecordKeys.currencyLang),
      _auth.getRecordRankings(RecordKeys.nameRegion('mundo')),
      _auth.getRecordRankings(RecordKeys.silhouettes),
    ];
  }

  @override void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    final tabs = [
      ('🎯', loc.tabDailyToday),
      ('🌐', loc.globalRanking),
      ('🦁', loc.rankAnimals),
      ('🚩', loc.menuFlags),
      ('🏛️', loc.menuCapitals),
      ('🌍', loc.menuWorldle),
      ('📊', loc.menuWorldMarket),
      ('🪞', loc.modeMirror),
      ('🕵️', loc.modeFakeHunter),
      ('🔢', loc.modeCensus),
      ('🧭', loc.modeBorders),
      ('🛂', loc.modePassport),
      ('🗺️', loc.statAtlasWorld),
      ('🗾', loc.modeSilhouettes),
    ];
    _RankTab tab(int i, String key, String icon, String unit) => _RankTab(
        future: _futures[i], scoreKey: key, icon: icon, unit: unit,
        emptyLabel: loc.rankNobody, emptyBtn: loc.rankBeFirst,
        unknownLabel: loc.rankUnknown);

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: Geo.yellow,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.rankings,
            subtitle: loc.rankingsSub,
            emoji: '🏆',
            accent: Geo.yellow),
          SizedBox(
            height: 46,
            child: TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(colors: [
                  Geo.yellow.withAlpha(70), Geo.yellow.withAlpha(30)]),
                border: Border.all(color: Geo.yellow.withAlpha(150))),
              labelColor: Geo.yellow,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w900),
              unselectedLabelStyle: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w600),
              tabs: [
                for (final t in tabs)
                  Tab(height: 38, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Geo.border)),
                    alignment: Alignment.center,
                    child: Text('${t.$1} ${t.$2}'))),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(child: TabBarView(controller: _tabCtrl, children: [
            tab(0, 'dailyScore',                  '🎯', loc.unitPoints),
            tab(1, 'globalStars',                 '⭐', loc.starsWord),
            tab(2, GameCategory.animals.totalKey, '⭐', loc.starsWord),
            tab(3, 'flagsRecord',                 '🔥', loc.unitStreak),
            tab(4, 'capitalsRecord',              '🔥', loc.unitStreak),
            tab(5, 'worldleRecord',               '🔥', loc.unitStreak),
            tab(6, 'worldMarketRecord',           '🔥', loc.unitStreak),
            tab(7, RecordKeys.reverseFlags,       '🏆', loc.statCorrect),
            tab(8, RecordKeys.trueFalse,          '🏆', loc.statCorrect),
            tab(9, RecordKeys.order,              '🔥', loc.statRounds),
            tab(10, RecordKeys.neighbors,         '🏆', loc.statCorrect),
            tab(11, RecordKeys.currencyLang,      '🏆', loc.statCorrect),
            tab(12, RecordKeys.nameRegion('mundo'), '🌍', loc.unitCountries),
            tab(13, RecordKeys.silhouettes,       '🏆', loc.statCorrect),
          ])),
        ])),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _RankTab extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> future;
  final String scoreKey, icon, unit, emptyLabel, emptyBtn, unknownLabel;
  const _RankTab({
    required this.future, required this.scoreKey, required this.icon,
    required this.unit, required this.emptyLabel, required this.emptyBtn,
    required this.unknownLabel,
  });

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: future,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Geo.yellow));
          }
          final myUid = FirebaseAuth.instance.currentUser?.uid;
          final list = (snap.data ?? [])
              .where((u) => ((u[scoreKey] as int?) ?? 0) > 0)
              .toList();

          if (list.isEmpty) {
            return Center(child: Column(
                mainAxisSize: MainAxisSize.min, children: [
              const Text('🧭', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 12),
              Text(emptyLabel, style: TextStyle(
                  color: Colors.white.withAlpha(140), fontSize: 14)),
              const SizedBox(height: 4),
              Text(emptyBtn, style: const TextStyle(
                  color: Geo.yellow, fontSize: 13,
                  fontWeight: FontWeight.bold)),
            ]));
          }

          String nameOf(Map<String, dynamic> u) =>
              (u['username'] as String?) ?? unknownLabel;
          int valueOf(Map<String, dynamic> u) => (u[scoreKey] as int?) ?? 0;
          bool isMe(Map<String, dynamic> u) =>
              myUid != null && u['uid'] == myUid;

          final rest = list.skip(3).toList();

          return Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                GeoAppear(child: _Podium(
                  entries: [
                    for (final u in list.take(3))
                      _PodiumEntry(nameOf(u), valueOf(u), isMe(u)),
                  ],
                  icon: icon)),
                if (rest.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  GeoSectionTitle(
                      context.watch<LanguageProvider>().loc.rankClassification(unit),
                      color: Geo.yellow),
                ],
                for (int i = 0; i < rest.length; i++)
                  GeoAppear(
                    index: i + 1,
                    child: _RankRow(
                      position: i + 4,
                      name: nameOf(rest[i]),
                      value: valueOf(rest[i]),
                      icon: icon,
                      me: isMe(rest[i]))),
              ]),
          ));
        });
}

class _PodiumEntry {
  final String name;
  final int value;
  final bool me;
  const _PodiumEntry(this.name, this.value, this.me);
}

class _Podium extends StatelessWidget {
  final List<_PodiumEntry> entries;
  final String icon;
  const _Podium({required this.entries, required this.icon});

  static const _medals  = ['🥇', '🥈', '🥉'];
  static const _colors  = [Color(0xFFFFD54F), Color(0xFFCFD8DC),
                           Color(0xFFD7A26B)];
  static const _heights = [112.0, 86.0, 68.0];

  @override
  Widget build(BuildContext context) {
    // Orden visual: 2º · 1º · 3º
    final order = [1, 0, 2].where((i) => i < entries.length).toList();
    return GeoCard(
      accent: Geo.yellow,
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final i in order)
            Expanded(child: _column(context, i, entries[i])),
        ]),
    );
  }

  Widget _column(BuildContext context, int i, _PodiumEntry e) {
    final c = _colors[i];
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(_medals[i], style: TextStyle(fontSize: i == 0 ? 34 : 26)),
      const SizedBox(height: 4),
      Container(
        width: i == 0 ? 58 : 48, height: i == 0 ? 58 : 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [c, c.withAlpha(120)]),
          border: Border.all(
              color: e.me ? Geo.accentL : Colors.white, width: e.me ? 3 : 2),
          boxShadow: [BoxShadow(color: c.withAlpha(90), blurRadius: 14)]),
        child: Center(child: Text(
            e.name.isNotEmpty ? e.name[0].toUpperCase() : '?',
            style: TextStyle(color: Geo.bgDeep,
                fontSize: i == 0 ? 24 : 19, fontWeight: FontWeight.w900)))),
      const SizedBox(height: 6),
      Text(e.me
          ? '${e.name} ${context.read<LanguageProvider>().loc.youSuffix}'
          : e.name,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: e.me ? Geo.accentL : Colors.white,
              fontSize: 12.5, fontWeight: FontWeight.w800)),
      Text('$icon ${e.value}', style: TextStyle(color: c,
          fontSize: 13, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Container(
        height: _heights[i],
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [c.withAlpha(110), c.withAlpha(20)]),
          border: Border(top: BorderSide(color: c, width: 2))),
        child: Center(child: Text('${i + 1}', style: TextStyle(
            color: Colors.white.withAlpha(200),
            fontSize: 28, fontWeight: FontWeight.w900)))),
    ]);
  }
}

class _RankRow extends StatelessWidget {
  final int position, value;
  final String name, icon;
  final bool me;
  const _RankRow({required this.position, required this.name,
      required this.value, required this.icon, required this.me});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: me ? Geo.accent.withAlpha(35) : Geo.bgCard.withAlpha(230),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
          color: me ? Geo.accentL : Geo.border, width: me ? 1.8 : 1)),
    child: Row(children: [
      SizedBox(width: 34, child: Text('#$position',
          style: const TextStyle(color: Colors.white54,
              fontSize: 14, fontWeight: FontWeight.w900))),
      Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (me ? Geo.accentL : Colors.white).withAlpha(25)),
        child: Center(child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(color: me ? Geo.accentL : Colors.white70,
                fontWeight: FontWeight.w900)))),
      const SizedBox(width: 10),
      Expanded(child: Text(
          me ? '$name ${context.read<LanguageProvider>().loc.youSuffix}' : name,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: me ? Geo.accentL : Colors.white,
              fontWeight: FontWeight.w800, fontSize: 14.5))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Geo.yellow.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Geo.yellow.withAlpha(60))),
        child: Text('$icon $value', style: const TextStyle(
            color: Geo.yellow, fontWeight: FontWeight.w900, fontSize: 14))),
    ]));
}