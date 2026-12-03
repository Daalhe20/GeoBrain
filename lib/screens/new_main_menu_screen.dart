import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/country_directory.dart';
import '../models/game_category.dart';
import '../services/auth_service.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../widgets/coin_emoji.dart';
import '../widgets/geo_ui.dart';
import 'almanac_screen.dart';
import 'daily_challenge_screen.dart';
import 'edit_profile_screen.dart';
import 'friends_screen.dart';
import 'home_screen.dart';
import 'lives_quiz_screen.dart';
import 'name_countries_screen.dart';
import 'order_screen.dart';
import 'rankings_screen.dart';
import 'reverse_flags_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'trivia_screen.dart';
import 'true_false_screen.dart';
import 'worldle_screen.dart';
import 'world_market_screen.dart';

/// Pantalla raíz después del login: el "diario de expedición" del jugador.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  final _auth = AuthService();
  late final AnimationController _compass;

  @override
  void initState() {
    super.initState();
    _compass = AnimationController(
        vsync: this, duration: const Duration(seconds: 24))
      ..repeat();
  }

  @override
  void dispose() {
    _compass.dispose();
    super.dispose();
  }

  void _go(Widget page) => Navigator.push(context, PageRouteBuilder(
    pageBuilder: (_, a, __) => page,
    transitionsBuilder: (_, a, __, child) =>
        FadeTransition(opacity: a, child: child),
    transitionDuration: const Duration(milliseconds: 280)));

  Future<void> _confirmLogout() async {
    final loc = context.read<LanguageProvider>().loc;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GeoCard(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withAlpha(20),
                border: Border.all(
                    color: Colors.redAccent.withAlpha(80), width: 1.5)),
              child: const Icon(Icons.exit_to_app_rounded,
                  color: Colors.redAccent, size: 26)),
            const SizedBox(height: 16),
            Text(loc.logoutConfirmTitle,
                style: const TextStyle(color: Colors.white, fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(loc.logoutConfirmSub,
                style: TextStyle(color: Colors.white.withAlpha(120),
                    fontSize: 13),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Geo.border))),
                child: Text(loc.btnCancel,
                    style: const TextStyle(color: Colors.white54,
                        fontWeight: FontWeight.w700)))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
                child: Text(loc.btnLogout,
                    style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w800)))),
            ]),
          ]))));
    if (confirmed == true) {
      await _auth.logout();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc  = context.watch<LanguageProvider>().loc;
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName
        ?? user?.email?.split('@').first ?? loc.playerDefault;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _auth.userStream(),
            builder: (ctx, snap) {
              final d = snap.data?.data() ?? const <String, dynamic>{};
              int n(String k) => (d[k] as int?) ?? 0;

              final puzzleStars = GameCategory.values
                  .fold<int>(0, (s, c) => s + n(c.totalKey));
              final bestStreak = [
                n('flagsRecord'), n('capitalsRecord'),
                n('worldleRecord'), n('worldMarketRecord'),
              ].reduce(math.max);

              final puzzles = _Mode('🧩', loc.menuPuzzles, loc.menuPuzzlesSub,
                  const Color(0xFF1A7FD4), const Color(0xFF0D3F75),
                  '⭐ $puzzleStars', () => _go(const HomeScreen()));

              final quiz = [
                _Mode('🚩', loc.menuFlags, loc.menuFlagsSub,
                    const Color(0xFFFF6B35), const Color(0xFF7A2200),
                    '🔥 ${n('flagsRecord')}',
                    () => _go(const TriviaScreen(mode: TriviaMode.flags))),
                _Mode('🏛️', loc.menuCapitals, loc.menuCapitalsSub,
                    const Color(0xFF00C9A7), const Color(0xFF004D40),
                    '🔥 ${n('capitalsRecord')}',
                    () => _go(const TriviaScreen(mode: TriviaMode.capitals))),
                _Mode('🪞', loc.modeMirror, loc.modeMirrorSub,
                    const Color(0xFFE91E63), const Color(0xFF6A0F33),
                    '🏆 ${n(RecordKeys.reverseFlags)}',
                    () => _go(const ReverseFlagsScreen())),
                _Mode('🕵️', loc.modeFakeHunter, loc.modeFakeHunterSub,
                    const Color(0xFF26A69A), const Color(0xFF0B4A43),
                    '🏆 ${n(RecordKeys.trueFalse)}',
                    () => _go(const TrueFalseScreen())),
                _Mode('🧭', loc.modeBorders, loc.modeBordersSub,
                    const Color(0xFF8D6E63), const Color(0xFF3E2723),
                    '🏆 ${n(RecordKeys.neighbors)}',
                    () => _go(LivesQuizScreen.neighbors())),
                _Mode('🛂', loc.modePassport, loc.modePassportSub,
                    const Color(0xFFFFB300), const Color(0xFF6D4C00),
                    '🏆 ${n(RecordKeys.currencyLang)}',
                    () => _go(LivesQuizScreen.currencyLanguage())),
              ];

              final data = [
                _Mode('🌍', loc.menuWorldle, loc.menuWorldleSub,
                    const Color(0xFF6C3CE1), const Color(0xFF2A0F6B),
                    '🔥 ${n('worldleRecord')}',
                    () => _go(const WorldleScreen())),
                _Mode('📊', loc.menuWorldMarket, loc.menuWorldMarketSub,
                    const Color(0xFF0288D1), const Color(0xFF01325A),
                    '🔥 ${n('worldMarketRecord')}',
                    () => _go(const WorldMarketScreen())),
                _Mode('🔢', loc.modeCensus, loc.modeCensusSub,
                    const Color(0xFFFF9800), const Color(0xFF7A3E00),
                    '🔥 ${n(RecordKeys.order)}',
                    () => _go(const OrderScreen())),
                _Mode('🗾', loc.modeSilhouettes, loc.modeSilhouettesSub,
                    const Color(0xFF26C6DA), const Color(0xFF00525C),
                    '🏆 ${n(RecordKeys.silhouettes)}',
                    () => _go(LivesQuizScreen.silhouettes())),
                _Mode('🗺️', loc.modeAtlas, loc.modeAtlasSub,
                    const Color(0xFF5C6BC0), const Color(0xFF1A237E),
                    '🌍 ${n(RecordKeys.nameRegion('europa'))}/50',
                    () => _go(const NameCountriesScreen())),
              ];

              final playedToday = d['dailyLast'] == AuthService.todayKey;
              final yesterday = AuthService.dayKey(
                  DateTime.now().subtract(const Duration(days: 1)));
              final dailyStreak = (playedToday || d['dailyLast'] == yesterday)
                  ? n('dailyStreak') : 0;

              return Column(children: [
                _buildTopBar(name, n('coins'), n('magnifiers')),
                Expanded(child: Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      GeoAppear(child: _buildHero(
                          name, puzzleStars, bestStreak)),
                      const SizedBox(height: 14),
                      GeoAppear(index: 1, child: _DailyCard(
                        played: playedToday,
                        score: n('dailyScore'),
                        streak: dailyStreak,
                        onTap: () => _go(const DailyChallengeScreen()))),
                      const SizedBox(height: 20),
                      GeoSectionTitle(loc.menuPuzzles),
                      GeoAppear(index: 2, child: _BigModeTile(mode: puzzles)),
                      const SizedBox(height: 20),
                      GeoSectionTitle(loc.sectionQuestions,
                          color: const Color(0xFFFF8A65),
                          trailing: const _SwipeHint()),
                      GeoAppear(index: 3, child: _ModeCarousel(modes: quiz)),
                      const SizedBox(height: 20),
                      GeoSectionTitle(loc.sectionMapsData,
                          color: const Color(0xFFB39DDB),
                          trailing: const _SwipeHint()),
                      GeoAppear(index: 4, child: _ModeCarousel(modes: data)),
                      const SizedBox(height: 22),
                      GeoSectionTitle(loc.sectionLibrary,
                          color: const Color(0xFFBCAAA4)),
                      GeoAppear(index: 5, child: _AlmanacCard(
                          onTap: () => _go(const AlmanacScreen()))),
                      const SizedBox(height: 22),
                      GeoSectionTitle(loc.sectionBaseCamp),
                      GeoAppear(index: 6, child: Row(children: [
                        _DockItem(icon: Icons.storefront_rounded,
                            label: loc.shopTitle, color: Geo.yellow,
                            onTap: () => _go(const ShopScreen())),
                        _DockItem(icon: Icons.emoji_events_rounded,
                            label: loc.rankings,
                            color: const Color(0xFFFFB74D),
                            onTap: () => _go(const RankingsScreen())),
                        _DockItem(icon: Icons.people_rounded,
                            label: loc.friends, color: Geo.accentL,
                            onTap: () => _go(const FriendsScreen())),
                        _DockItem(icon: Icons.settings_rounded,
                            label: loc.settings, color: Colors.white70,
                            onTap: () => _go(const SettingsScreen())),
                      ])),
                    ]),
                ))),
              ]);
            }),
        ),
      ),
    );
  }

  // ── Barra superior ─────────────────────────────────────────────────────────
  Widget _buildTopBar(String name, int coins, int mags) {
    final loc = context.watch<LanguageProvider>().loc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(children: [
        _UserMenuButton(
          name: name,
          editProfileLabel: loc.editProfile,
          settingsLabel:    loc.settings,
          logoutLabel:      loc.logout,
          onEditProfile: () => _go(const EditProfileScreen()),
          onSettings:    () => _go(const SettingsScreen()),
          onLogout:      _confirmLogout,
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${loc.hello}, $name 👋',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.w900, fontSize: 16)),
          Text(loc.whatToExplore,
              style: TextStyle(color: Colors.white.withAlpha(110),
                  fontSize: 11.5)),
        ])),
        GeoChip(
          leading: const CoinEmoji(size: 13),
          label: '$coins', color: Geo.yellow,
          onTap: () => _go(const ShopScreen())),
        const SizedBox(width: 6),
        GeoChip.emoji('🔍', '$mags', Geo.accentL),
      ]),
    );
  }

  // ── Tarjeta de bienvenida con brújula ──────────────────────────────────────
  AppLocalizations get _l => context.read<LanguageProvider>().loc;

  Widget _buildHero(String name, int stars, int bestStreak) => GeoCard(
    accent: Geo.accent,
    padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
    child: Row(children: [
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 54, height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(
                color: Geo.accent.withAlpha(120), blurRadius: 14)]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset('assets/images/geobrain.png',
                fit: BoxFit.cover))),
        const SizedBox(height: 8),
        Text(_l.expeditionDiaryOf(name),
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withAlpha(120),
                fontSize: 12)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          GeoChip(
            leading: const Icon(Icons.star_rounded,
                color: Geo.yellow, size: 15),
            label: _l.starsCount(stars), color: Geo.yellow),
          GeoChip.emoji('🔥', _l.bestStreakN(bestStreak),
              const Color(0xFFFF7043)),
        ]),
      ])),
      const SizedBox(width: 8),
      AnimatedBuilder(
        animation: _compass,
        builder: (_, __) => SizedBox(
          width: 92, height: 92,
          child: CustomPaint(painter: _CompassPainter(
              _compass.value * 2 * math.pi)))),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Datos de un modo de juego
// ─────────────────────────────────────────────────────────────────────────────
class _Mode {
  final String emoji, title, sub, stat;
  final Color c1, c2;
  final VoidCallback onTap;
  const _Mode(this.emoji, this.title, this.sub, this.c1, this.c2,
      this.stat, this.onTap);
}

class _BigModeTile extends StatelessWidget {
  final _Mode mode;
  const _BigModeTile({required this.mode});

  @override
  Widget build(BuildContext context) => GeoPressable(
    onTap: mode.onTap,
    child: Container(
      height: 128,
      decoration: _tileDeco(mode),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(children: [
          Positioned(right: -18, bottom: -30, child: Opacity(
              opacity: 0.16,
              child: Text(mode.emoji,
                  style: const TextStyle(fontSize: 120)))),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              _EmojiBadge(mode.emoji, size: 62),
              const SizedBox(width: 16),
              Expanded(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(mode.title, style: const TextStyle(
                        color: Colors.white, fontSize: 22,
                        fontWeight: FontWeight.w900))),
                  const SizedBox(height: 4),
                  Text(mode.sub, maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withAlpha(200),
                          fontSize: 12.5)),
                  const SizedBox(height: 8),
                  _StatPill(mode.stat),
                ])),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white70, size: 18),
            ])),
        ])),
    ),
  );
}

class _ModeTile extends StatelessWidget {
  final _Mode mode;
  const _ModeTile({required this.mode});

  @override
  Widget build(BuildContext context) => GeoPressable(
    onTap: mode.onTap,
    child: Container(
      height: 156,
      decoration: _tileDeco(mode),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(children: [
          Positioned(right: -14, bottom: -22, child: Opacity(
              opacity: 0.14,
              child: Text(mode.emoji,
                  style: const TextStyle(fontSize: 86)))),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  _EmojiBadge(mode.emoji, size: 44),
                  const Spacer(),
                  _StatPill(mode.stat),
                ]),
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(mode.title,
                      style: const TextStyle(color: Colors.white,
                          fontSize: 18, fontWeight: FontWeight.w900))),
                const SizedBox(height: 3),
                Text(mode.sub, maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withAlpha(190),
                        fontSize: 11, height: 1.25)),
              ])),
        ])),
    ),
  );
}

/// Fila de modos que se desliza en horizontal (pensada para móvil).
class _ModeCarousel extends StatelessWidget {
  final List<_Mode> modes;
  const _ModeCarousel({required this.modes});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 166,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      itemCount: modes.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, i) => SizedBox(
          width: 158, child: _ModeTile(mode: modes[i])),
    ),
  );
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(context.watch<LanguageProvider>().loc.swipeHint,
          style: TextStyle(color: Colors.white.withAlpha(90),
          fontSize: 10.5, fontWeight: FontWeight.w700)),
      Icon(Icons.chevron_right_rounded,
          color: Colors.white.withAlpha(90), size: 16),
    ]);
}

/// Acceso al Cuaderno de bitácora.
class _AlmanacCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AlmanacCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return GeoPressable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF6D4C41), Color(0xFF2B1D18)]),
        border: Border.all(color: Colors.white.withAlpha(40)),
        boxShadow: [BoxShadow(color: const Color(0xFF8D6E63).withAlpha(70),
            blurRadius: 18, offset: const Offset(0, 7))]),
      child: Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(30),
            border: Border.all(color: Colors.white.withAlpha(80))),
          child: const Center(child: Text('📔',
              style: TextStyle(fontSize: 28)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(loc.logbook, style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19, fontWeight: FontWeight.w900))),
            const SizedBox(height: 3),
            Text(loc.logbookSub(CountryDirectory.all.length),
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withAlpha(190),
                    fontSize: 12)),
          ])),
        const Icon(Icons.arrow_forward_ios_rounded,
            color: Colors.white70, size: 18),
      ])),
  );
  }
}

/// Tarjeta destacada del Reto diario.
class _DailyCard extends StatelessWidget {
  final bool played;
  final int score, streak;
  final VoidCallback onTap;
  const _DailyCard({required this.played, required this.score,
      required this.streak, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return GeoPressable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: played
                ? const [Color(0xFF3A2C6E), Color(0xFF1A1440)]
                : const [Color(0xFF8E6CFF), Color(0xFF4527A0)]),
        border: Border.all(
            color: played ? Colors.white.withAlpha(40) : Geo.yellow,
            width: played ? 1 : 1.6),
        boxShadow: [BoxShadow(
            color: const Color(0xFF7C4DFF).withAlpha(played ? 40 : 110),
            blurRadius: 20, offset: const Offset(0, 7))]),
      child: Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(30),
            border: Border.all(color: Colors.white.withAlpha(80))),
          child: Icon(
              played ? Icons.event_available_rounded
                     : Icons.calendar_month_rounded,
              color: Colors.white, size: 28)),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Flexible(child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(loc.modeDaily.toUpperCase(),
                  style: const TextStyle(color: Colors.white,
                  fontSize: 17, fontWeight: FontWeight.w900,
                  letterSpacing: 0.8)))),
              if (!played) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Geo.yellow,
                    borderRadius: BorderRadius.circular(8)),
                  child: Text(loc.dailyNewBadge, style: const TextStyle(
                      color: Colors.black, fontSize: 9.5,
                      fontWeight: FontWeight.w900))),
              ],
            ]),
            const SizedBox(height: 3),
            Text(
              played
                  ? loc.dailyTodayScore(score)
                  : loc.dailyCardSub,
              style: TextStyle(color: Colors.white.withAlpha(200),
                  fontSize: 12.5)),
          ])),
        if (streak > 0)
          Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🔥', style: TextStyle(fontSize: 22)),
            Text('$streak', style: const TextStyle(color: Colors.white,
                fontSize: 15, fontWeight: FontWeight.w900)),
          ])
        else
          const Icon(Icons.arrow_forward_ios_rounded,
              color: Colors.white70, size: 18),
      ])),
  );
  }
}

BoxDecoration _tileDeco(_Mode m) => BoxDecoration(
  borderRadius: BorderRadius.circular(22),
  gradient: LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [m.c1, m.c2]),
  border: Border.all(color: Colors.white.withAlpha(40)),
  boxShadow: [
    BoxShadow(color: m.c1.withAlpha(70), blurRadius: 18,
        offset: const Offset(0, 7)),
    BoxShadow(color: Colors.black.withAlpha(70), blurRadius: 6,
        offset: const Offset(0, 3)),
  ]);

class _EmojiBadge extends StatelessWidget {
  final String emoji;
  final double size;
  const _EmojiBadge(this.emoji, {required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withAlpha(30),
      border: Border.all(color: Colors.white.withAlpha(70), width: 1.5)),
    child: Center(child: Text(emoji,
        style: TextStyle(fontSize: size * 0.5))));
}

class _StatPill extends StatelessWidget {
  final String text;
  const _StatPill(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.black.withAlpha(60),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withAlpha(45))),
    child: Text(text, style: const TextStyle(color: Colors.white,
        fontSize: 11.5, fontWeight: FontWeight.w900)));
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _DockItem({required this.icon, required this.label,
      required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: GeoCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Column(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withAlpha(25),
            border: Border.all(color: color.withAlpha(90))),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(height: 8),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70,
                fontSize: 11.5, fontWeight: FontWeight.w700)),
      ])),
  ));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Avatar con menú desplegable
// ─────────────────────────────────────────────────────────────────────────────
class _UserMenuButton extends StatelessWidget {
  final String name, editProfileLabel, settingsLabel, logoutLabel;
  final VoidCallback onEditProfile, onSettings, onLogout;
  const _UserMenuButton({
    required this.name, required this.editProfileLabel,
    required this.settingsLabel, required this.logoutLabel,
    required this.onEditProfile, required this.onSettings,
    required this.onLogout,
  });

  PopupMenuItem<String> _item(String v, IconData icon, String label,
      Color color) => PopupMenuItem<String>(
    value: v, height: 46,
    child: Row(children: [
      Container(width: 32, height: 32,
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 17)),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(
          color: v == 'logout' ? Colors.redAccent : Colors.white,
          fontSize: 14)),
    ]));

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    offset: const Offset(0, 56),
    color: Geo.bgCard,
    elevation: 8,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Geo.border)),
    onSelected: (v) {
      if (v == 'edit')     onEditProfile();
      if (v == 'settings') onSettings();
      if (v == 'logout')   onLogout();
    },
    itemBuilder: (_) => [
      PopupMenuItem<String>(enabled: false, height: 36,
          child: Text(name, style: const TextStyle(color: Colors.white54,
              fontSize: 11, fontWeight: FontWeight.w600))),
      const PopupMenuDivider(),
      _item('edit', Icons.edit_rounded, editProfileLabel, Geo.accent),
      _item('settings', Icons.settings_rounded, settingsLabel,
          Colors.white70),
      const PopupMenuDivider(),
      _item('logout', Icons.exit_to_app_rounded, logoutLabel,
          Colors.redAccent),
    ],
    child: Container(
      width: 46, height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
            colors: [Geo.accentL, Geo.accent, Geo.accentD]),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(
            color: Geo.accent.withAlpha(110), blurRadius: 12)]),
      child: Center(child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.w900, fontSize: 19)))),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Brújula giratoria
// ─────────────────────────────────────────────────────────────────────────────
class _CompassPainter extends CustomPainter {
  final double angle;
  const _CompassPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    canvas.drawCircle(c, r, Paint()
      ..shader = RadialGradient(colors: [
        Geo.accent.withAlpha(60), Geo.bgCard,
      ]).createShader(Rect.fromCircle(center: c, radius: r)));
    canvas.drawCircle(c, r - 1, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Geo.accentL.withAlpha(150));

    final tick = Paint()
      ..color = Colors.white.withAlpha(90)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 24; i++) {
      final a = i * math.pi / 12 + angle;
      final inner = i % 6 == 0 ? r * 0.70 : r * 0.82;
      canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * inner,
          c + Offset(math.cos(a), math.sin(a)) * (r - 4), tick);
    }

    // Aguja (apunta siempre al norte, ligeramente oscilante)
    final wobble = math.sin(angle * 3) * 0.12;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(wobble);
    canvas.drawPath(Path()
      ..moveTo(0, -r * 0.62)
      ..lineTo(r * 0.12, 0)
      ..lineTo(-r * 0.12, 0)
      ..close(), Paint()..color = const Color(0xFFFF5252));
    canvas.drawPath(Path()
      ..moveTo(0, r * 0.62)
      ..lineTo(r * 0.12, 0)
      ..lineTo(-r * 0.12, 0)
      ..close(), Paint()..color = Colors.white.withAlpha(200));
    canvas.restore();
    canvas.drawCircle(c, r * 0.08, Paint()..color = Geo.bgDeep);

    final tp = TextPainter(
      text: const TextSpan(text: 'N', style: TextStyle(
          color: Color(0xFFFF5252), fontSize: 11,
          fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - r * 0.98));
  }

  @override
  bool shouldRepaint(_CompassPainter o) => o.angle != angle;
}