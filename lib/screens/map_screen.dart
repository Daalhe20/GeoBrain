import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_category.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import 'friends_screen.dart';
import 'game_screen.dart';
import 'rankings_screen.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep = Color(0xFF07101E);
const _kBgCard = Color(0xFF0D1C2E);
const _kBorder = Color(0xFF1A3A5C);
const _kYellow = Color(0xFFFFC107);

// ── Layout del mapa ───────────────────────────────────────────────────────────
const int    _kTotal   = 100;  // niveles totales
const int    _kPerSect = 10;   // niveles por región
const double _kStep    = 118;  // separación vertical entre niveles
const double _kSectGap = 96;   // hueco extra para el cartel de cada región
const double _kTopPad  = 230;  // espacio bajo la cabecera flotante
const double _kMaxW    = 520;  // ancho máximo del camino (web / tablet)

double _levelY(int level) {
  final sect = (level - 1) ~/ _kPerSect;
  return _kTopPad + (sect + 1) * _kSectGap + (level - 1) * _kStep;
}

double _levelXFrac(int level) => 0.5 + 0.30 * math.sin((level - 1) * 0.62);

Offset _levelPos(int level, double w) =>
    Offset(_levelXFrac(level) * w, _levelY(level));

double _bannerCenterY(int sect) =>
    _levelY(sect * _kPerSect + 1) - (_kStep + _kSectGap) / 2;

double get _canvasH => _levelY(_kTotal) + 220;

// ─────────────────────────────────────────────────────────────────────────────
//  MapScreen
// ─────────────────────────────────────────────────────────────────────────────
class MapScreen extends StatefulWidget {
  final GameCategory category;
  const MapScreen({super.key, required this.category});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  final _auth   = AuthService();
  final _scroll = ScrollController();
  late final AnimationController _pulse;

  int           _currentLevel = 1;
  Map<int, int> _stars        = {};
  bool          _loading      = true;

  _Palette get _pal => _Palette.of(widget.category);
  List<_Section> get _sections => _Section.of(widget.category);
  bool get _allDone => (_stars[_kTotal] ?? 0) > 0;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _loadProgress();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ── Datos ────────────────────────────────────────────────────────────────
  Future<void> _loadProgress({bool scroll = true}) async {
    final level = await _auth.getUserLevel(category: widget.category);
    final stars = await _auth.getLevelStars(category: widget.category);
    if (!mounted) return;
    setState(() {
      _currentLevel = math.min(math.max(level, 1), _kTotal);
      _stars        = stars;
      _loading      = false;
    });
    if (scroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
    }
  }

  void _scrollToCurrent() {
    if (!_scroll.hasClients) return;
    final pos    = _scroll.position;
    final target = (_levelY(_currentLevel) - pos.viewportDimension / 2)
        .clamp(0.0, pos.maxScrollExtent)
        .toDouble();
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic);
  }

  /// Abre un nivel. Si el jugador pulsa "Siguiente nivel" al terminar,
  /// GameScreen devuelve el número del siguiente y lo abrimos directamente.
  Future<void> _enterLevel(int level) async {
    final next = await Navigator.push<int>(context, PageRouteBuilder<int>(
      pageBuilder: (_, a, __) =>
          GameScreen(level: level, category: widget.category),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    ));
    if (!mounted) return;
    await _loadProgress(scroll: next == null);
    if (next != null && next <= _kTotal && mounted) _enterLevel(next);
  }

  void _showLocked() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.lock_rounded, color: Colors.white70, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(_l.lockedLevel.replaceFirst('🔒 ', ''))),
      ]),
      backgroundColor: _kBgCard,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _kBorder))));
  }

  // ── Build ────────────────────────────────────────────────────────────────
  /// Textos en el idioma elegido (build se suscribe con watch).
  AppLocalizations get _l => context.read<LanguageProvider>().loc;

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: _kBgDeep,
      body: Stack(children: [
        Positioned.fill(child: _loading ? _buildLoading() : _buildMap()),
        _buildHeader(),
        if (!_loading) _buildPlayButton(),
      ]),
    );
  }

  Widget _buildLoading() => Container(
    color: _kBgDeep,
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(width: 48, height: 48,
          child: CircularProgressIndicator(
              color: _pal.accent, strokeWidth: 3.5)),
      const SizedBox(height: 16),
      Text(_l.loadingMap,
          style: TextStyle(color: _pal.accentLight,
              fontSize: 14, fontWeight: FontWeight.bold)),
    ])));

  // ── Mapa ─────────────────────────────────────────────────────────────────
  Widget _buildMap() => LayoutBuilder(builder: (ctx, box) {
    final fullW = box.maxWidth;
    final w     = math.min(fullW, _kMaxW);
    final bands = List.generate(
        _kTotal ~/ _kPerSect, (s) => _bannerCenterY(s) - 60);

    return ScrollConfiguration(
      behavior: const _NoGlowBehavior(),
      child: SingleChildScrollView(
        controller: _scroll,
        child: SizedBox(
          width: fullW, height: _canvasH,
          child: Stack(children: [
            Positioned.fill(child: RepaintBoundary(child: CustomPaint(
                painter: _TerrainPainter(accent: _pal.accent, bands: bands)))),
            Positioned(
              left: (fullW - w) / 2, top: 0, width: w, height: _canvasH,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: RepaintBoundary(child: CustomPaint(
                  painter: _RoutePainter(
                    width: w, current: _currentLevel,
                    allDone: _allDone,
                    accent: _pal.accent, accentLight: _pal.accentLight)))),
                ..._buildDecorations(w),
                ...List.generate(_kTotal ~/ _kPerSect, _buildSectionBanner),
                ...List.generate(_kTotal, (i) => _buildNode(i + 1, w)),
              ])),
          ])),
      ),
    );
  });

  List<Widget> _buildDecorations(double w) {
    final rng   = math.Random(widget.category.index * 31 + 7);
    final decos = _pal.decorations;
    final out   = <Widget>[];
    for (int i = 0; i < 18; i++) {
      final y    = 360.0 + i * 640.0 + rng.nextDouble() * 200;
      if (y > _canvasH - 200) break;
      final left = i.isEven;
      out.add(Positioned(
        left:  left ? 4 + rng.nextDouble() * 20 : null,
        right: left ? null : 4 + rng.nextDouble() * 20,
        top: y,
        child: IgnorePointer(child: Opacity(
          opacity: 0.10 + rng.nextDouble() * 0.08,
          child: Text(decos[i % decos.length],
              style: TextStyle(fontSize: 40 + rng.nextDouble() * 22))))));
    }
    return out;
  }

  // ── Cartel de región ─────────────────────────────────────────────────────
  Widget _buildSectionBanner(int s) {
    final sec      = _sections[s];
    final first    = s * _kPerSect + 1;
    final last     = first + _kPerSect - 1;
    final unlocked = first <= _currentLevel;
    int done = 0, stars = 0;
    for (int l = first; l <= last; l++) {
      final st = _stars[l] ?? 0;
      if (st > 0) done++;
      stars += st;
    }
    final complete = done == _kPerSect;

    return Positioned(
      left: 14, right: 14, top: _bannerCenterY(s) - 34, height: 68,
      child: Opacity(
        opacity: unlocked ? 1 : 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(colors: [
              sec.color.withAlpha(unlocked ? 45 : 15),
              _kBgCard.withAlpha(235),
            ]),
            border: Border.all(
                color: complete
                    ? _kYellow.withAlpha(160)
                    : sec.color.withAlpha(unlocked ? 110 : 40),
                width: 1.5),
            boxShadow: [BoxShadow(
                color: Colors.black.withAlpha(90),
                blurRadius: 12, offset: const Offset(0, 5))]),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: sec.color.withAlpha(35),
                border: Border.all(color: sec.color.withAlpha(120))),
              child: Center(child: Text(sec.emoji,
                  style: const TextStyle(fontSize: 22)))),
            const SizedBox(width: 12),
            Expanded(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_l.regionLevels(s + 1, first, last),
                    style: TextStyle(color: sec.color.withAlpha(200),
                        fontSize: 9, fontWeight: FontWeight.w900,
                        letterSpacing: 1.2)),
                const SizedBox(height: 3),
                Text(_l.sectionName(sec.name),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 15, fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis),
              ])),
            if (!unlocked)
              const Icon(Icons.lock_rounded, color: Colors.white38, size: 20)
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(complete
                            ? Icons.emoji_events_rounded
                            : Icons.star_rounded,
                        color: _kYellow, size: 14),
                    const SizedBox(width: 3),
                    Text('$stars/${_kPerSect * 5}',
                        style: const TextStyle(color: _kYellow,
                            fontSize: 12, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 5),
                  SizedBox(width: 64, child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: done / _kPerSect,
                      minHeight: 5,
                      backgroundColor: Colors.white.withAlpha(18),
                      valueColor: AlwaysStoppedAnimation(sec.color)))),
                ]),
          ]),
        ),
      ),
    );
  }

  // ── Nodo de nivel ────────────────────────────────────────────────────────
  Widget _buildNode(int level, double w) {
    final st       = _stars[level] ?? 0;
    final done     = st > 0;
    final unlocked = done || level <= _currentLevel;
    final current  = level == _currentLevel && !done;
    final boss     = level % _kPerSect == 0;
    final size     = current ? 72.0 : boss ? 64.0 : 54.0;
    final p        = _levelPos(level, w);
    final rawName  = CategoryPhotos.getLevelName(widget.category, level);
    final name     = rawName == null ? null : _l.animalName(rawName);
    const boxW     = 130.0;
    const topArea  = 24.0;

    final body = _nodeBody(
        level: level, size: size, done: done, current: current,
        unlocked: unlocked, boss: boss, stars: st);

    return Positioned(
      left: p.dx - boxW / 2,
      top:  p.dy - size / 2 - topArea,
      width: boxW,
      child: GestureDetector(
        onTap: () => unlocked ? _enterLevel(level) : _showLocked(),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: topArea,
            child: done
                ? _starsRow(st)
                : current
                    ? _youChip()
                    : null),
          current ? _pulsing(body, size) : body,
          if (name != null) ...[
            const SizedBox(height: 4),
            Text(unlocked ? name : '???',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: current
                      ? _pal.accentLight
                      : done ? Colors.white70 : Colors.white24,
                  fontSize: current ? 12 : 10.5,
                  fontWeight: current ? FontWeight.w900 : FontWeight.w700,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 6)])),
          ],
        ]),
      ),
    );
  }

  Widget _nodeBody({
    required int level, required double size, required bool done,
    required bool current, required bool unlocked, required bool boss,
    required int stars,
  }) {
    final perfect = stars == 5;
    final ring = perfect
        ? const [Color(0xFFFFE082), Color(0xFFFFB300)]
        : done
            ? [_pal.accentLight, _pal.accent]
            : current
                ? [Colors.white, _pal.accentLight]
                : const [Color(0xFF22344F), Color(0xFF16243A)];
    final fill = current
        ? [_pal.accentLight, _pal.accent, _pal.accentDark]
        : done
            ? const [Color(0xFF173352), _kBgCard]
            : const [Color(0xFF101C2D), Color(0xFF0A1422)];

    BoxDecoration deco(List<Color> colors, double radiusF, {bool radial = false,
        List<BoxShadow>? shadow}) => BoxDecoration(
      shape: boss ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: boss ? BorderRadius.circular(size * radiusF) : null,
      gradient: radial
          ? RadialGradient(
              center: const Alignment(-0.3, -0.4), radius: 1.0, colors: colors)
          : LinearGradient(
              colors: colors,
              begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: shadow);

    Widget content;
    if (!unlocked) {
      content = Icon(Icons.lock_rounded,
          color: Colors.white.withAlpha(50), size: size * 0.36);
    } else if (boss) {
      content = Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.emoji_events_rounded,
            color: done ? _kYellow : Colors.white, size: size * 0.32),
        Text('$level', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: size * 0.22, height: 1)),
      ]);
    } else {
      content = Text('$level', style: TextStyle(
          color: Colors.white.withAlpha(current || done ? 255 : 150),
          fontWeight: FontWeight.w900,
          fontSize: size * 0.36));
    }

    final node = Container(
      width: size, height: size,
      padding: EdgeInsets.all(current ? 3.5 : 2.5),
      decoration: deco(ring, 0.30, shadow: [
        BoxShadow(color: Colors.black.withAlpha(130),
            blurRadius: 10, offset: const Offset(0, 5)),
        if (done || current)
          BoxShadow(
              color: (perfect ? _kYellow : _pal.accent).withAlpha(90),
              blurRadius: 16),
      ]),
      child: Container(
        decoration: deco(fill, 0.26, radial: true),
        child: Center(child: content)),
    );

    if (!perfect) return node;
    return Stack(clipBehavior: Clip.none, children: [
      node,
      Positioned(
        right: -4, top: -6,
        child: Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _kBgDeep,
            border: Border.all(color: _kYellow, width: 1.5)),
          child: const Center(
              child: Text('👑', style: TextStyle(fontSize: 11))))),
    ]);
  }

  Widget _pulsing(Widget child, double size) => AnimatedBuilder(
    animation: _pulse,
    builder: (_, c) {
      final v   = _pulse.value;
      final ext = size * 0.22 * v;
      return Stack(clipBehavior: Clip.none, alignment: Alignment.center,
          children: [
        Positioned(
          left: -ext, top: -ext, right: -ext, bottom: -ext,
          child: IgnorePointer(child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: _pal.accentLight.withAlpha(((1 - v) * 200).toInt()),
                  width: 2.5))))),
        Transform.scale(scale: 1 + v * 0.05, child: c),
      ]);
    },
    child: child);

  Widget _starsRow(int stars) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(5, (i) => Icon(
      Icons.star_rounded,
      size: 13,
      color: i < stars ? _kYellow : Colors.white.withAlpha(28),
      shadows: const [Shadow(color: Colors.black, blurRadius: 4)])));

  Widget _youChip() => AnimatedBuilder(
    animation: _pulse,
    builder: (_, c) =>
        Transform.translate(offset: Offset(0, -3 * _pulse.value), child: c),
    child: Center(child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(
            color: _pal.accent.withAlpha(120), blurRadius: 10)]),
      child: Text(_l.playHere, style: TextStyle(
          color: _pal.accentDark, fontSize: 9,
          fontWeight: FontWeight.w900, letterSpacing: 0.8)))));

  // ── Cabecera flotante ────────────────────────────────────────────────────
  Widget _buildHeader() {
    final doneLevels = _stars.values.where((v) => v > 0).length;
    final totalStars = _stars.values.fold<int>(0, (a, b) => a + b);

    return Positioned(
      top: 0, left: 0, right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [_kBgDeep, _kBgDeep.withAlpha(235), _kBgDeep.withAlpha(0)],
            stops: const [0.0, 0.75, 1.0])),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  _circleBtn(Icons.arrow_back_ios_new_rounded,
                      () => Navigator.pop(context), iconSize: 16),
                  const SizedBox(width: 12),
                  Text(widget.category.emoji,
                      style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 8),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.category.label(_l),
                          style: const TextStyle(color: Colors.white,
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      Text(_allDone
                              ? _l.mapCompleted
                              : _l.levelOf(_currentLevel, _kTotal),
                          style: TextStyle(color: _pal.accentLight,
                              fontSize: 11, fontWeight: FontWeight.bold)),
                    ])),
                  _circleBtn(Icons.people_rounded, () => Navigator.push(
                      context, MaterialPageRoute(
                          builder: (_) => const FriendsScreen())),
                      color: const Color(0xFF42A5F5)),
                  const SizedBox(width: 8),
                  _circleBtn(Icons.emoji_events_rounded, () => Navigator.push(
                      context, MaterialPageRoute(
                          builder: (_) =>
                              RankingsScreen(category: widget.category))),
                      color: _kYellow),
                ]),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: _kBgCard.withAlpha(240),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _kBorder)),
                  child: Row(children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(_l.progressWord, style: const TextStyle(
                              color: Colors.white54, fontSize: 11)),
                          const Spacer(),
                          Text(_l.levelsProgress(doneLevels, _kTotal),
                              style: const TextStyle(color: Colors.white70,
                                  fontSize: 11, fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: doneLevels / _kTotal,
                            minHeight: 7,
                            backgroundColor: Colors.white.withAlpha(15),
                            valueColor:
                                AlwaysStoppedAnimation(_pal.accent))),
                      ])),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: _kYellow.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _kYellow.withAlpha(70))),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded,
                            color: _kYellow, size: 16),
                        const SizedBox(width: 3),
                        Text('$totalStars',
                            style: const TextStyle(color: _kYellow,
                                fontSize: 14, fontWeight: FontWeight.w900)),
                        Text('/${_kTotal * 5}',
                            style: TextStyle(color: _kYellow.withAlpha(140),
                                fontSize: 10, fontWeight: FontWeight.bold)),
                      ])),
                  ])),
              ]),
            )),
          ),
        ),
      ),
    );
  }

  // ── Botón inferior "Jugar" ───────────────────────────────────────────────
  Widget _buildPlayButton() => Positioned(
    left: 0, right: 0, bottom: 0,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _circleBtn(Icons.my_location_rounded, _scrollToCurrent,
              color: _pal.accentLight, size: 50),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _enterLevel(_currentLevel),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                    colors: [_pal.accentLight, _pal.accent, _pal.accentDark]),
                border: Border.all(color: Colors.white.withAlpha(90)),
                boxShadow: [
                  BoxShadow(color: _pal.accent.withAlpha(120), blurRadius: 18,
                      offset: const Offset(0, 6)),
                  BoxShadow(color: Colors.black.withAlpha(120), blurRadius: 8),
                ]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 24),
                const SizedBox(width: 6),
                Text(_allDone
                        ? _l.replayLevel(_currentLevel)
                        : _l.playLevel(_currentLevel),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 16, fontWeight: FontWeight.w900)),
              ]))),
        ]),
      ),
    ),
  );

  Widget _circleBtn(IconData icon, VoidCallback onTap,
      {Color color = Colors.white70, double size = 42, double iconSize = 20}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _kBgCard,
            border: Border.all(color: _kBorder, width: 1.5),
            boxShadow: [BoxShadow(
                color: Colors.black.withAlpha(100), blurRadius: 8)]),
          child: Icon(icon, color: color, size: iconSize)));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Fondo: carta náutica (cuadrícula de coordenadas + curvas de nivel)
// ─────────────────────────────────────────────────────────────────────────────
class _TerrainPainter extends CustomPainter {
  final Color accent;
  final List<double> bands;
  const _TerrainPainter({required this.accent, required this.bands});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF07101E), Color(0xFF0A1830), Color(0xFF07101E),
                 Color(0xFF0A1830), Color(0xFF07101E)],
      ).createShader(Rect.fromLTWH(0, 0, w, h)));

    // Franjas alternas por región
    for (int s = 0; s < bands.length; s++) {
      if (s.isEven) continue;
      final top    = bands[s];
      final bottom = s + 1 < bands.length ? bands[s + 1] : h;
      canvas.drawRect(Rect.fromLTRB(0, top, w, bottom),
          Paint()..color = accent.withAlpha(7));
    }

    // Cuadrícula de coordenadas
    const step = 64.0;
    final grid = Paint()
      ..color = Colors.white.withAlpha(7)
      ..strokeWidth = 0.6;
    for (double x = 0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    final cross = Paint()
      ..color = Colors.white.withAlpha(16)
      ..strokeWidth = 1;
    for (double x = step; x < w; x += step * 3) {
      for (double y = step; y < h; y += step * 3) {
        canvas.drawLine(Offset(x - 4, y), Offset(x + 4, y), cross);
        canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), cross);
      }
    }

    // Curvas de nivel (estilo mapa topográfico)
    final rng = math.Random(11);
    for (int i = 0; i < (h / 380).ceil(); i++) {
      final c = Offset(rng.nextDouble() * w, rng.nextDouble() * h);
      final rot = rng.nextDouble() * math.pi;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(rot);
      for (int k = 1; k <= 4; k++) {
        final rx = 26.0 + k * 22;
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: rx * 2, height: rx * 1.2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = (k.isEven ? accent : Colors.white)
                  .withAlpha(18 - k * 3));
      }
      canvas.restore();
    }

    // Estrellas
    final sr = math.Random(5);
    final dot = Paint();
    for (int i = 0; i < (h / 45).ceil(); i++) {
      dot.color = Colors.white.withAlpha(30 + sr.nextInt(70));
      canvas.drawCircle(
          Offset(sr.nextDouble() * w, sr.nextDouble() * h),
          0.4 + sr.nextDouble() * 1.2, dot);
    }
  }

  @override
  bool shouldRepaint(_TerrainPainter o) =>
      o.accent != accent || o.bands.length != bands.length;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Ruta: tramo recorrido iluminado y tramo pendiente punteado
// ─────────────────────────────────────────────────────────────────────────────
class _RoutePainter extends CustomPainter {
  final double width;
  final int current;
  final bool allDone;
  final Color accent, accentLight;
  const _RoutePainter({
    required this.width, required this.current, required this.allDone,
    required this.accent, required this.accentLight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pts = List.generate(_kTotal, (i) => _levelPos(i + 1, width));

    final glow = Paint()
      ..color = accent.withAlpha(70)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final base = Paint()
      ..color = accent
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final inner = Paint()
      ..color = accentLight.withAlpha(210)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final shadow = Paint()
      ..color = Colors.black.withAlpha(70)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dash = Paint()
      ..color = Colors.white.withAlpha(50)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(i - 1, 0)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[math.min(i + 2, pts.length - 1)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      final seg = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);

      final done = allDone || i + 2 <= current;
      if (done) {
        canvas.drawPath(seg, glow);
        canvas.drawPath(seg, base);
        canvas.drawPath(seg, inner);
      } else {
        canvas.drawPath(seg, shadow);
        for (final m in seg.computeMetrics()) {
          double d = 0;
          while (d < m.length) {
            canvas.drawPath(
                m.extractPath(d, math.min(d + 9, m.length)), dash);
            d += 17;
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_RoutePainter o) =>
      o.current != current || o.width != width ||
      o.allDone != allDone || o.accent != accent;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Tema por categoría
// ─────────────────────────────────────────────────────────────────────────────
class _Palette {
  final Color accent, accentLight, accentDark;
  final List<String> decorations;
  const _Palette({
    required this.accent, required this.accentLight,
    required this.accentDark, required this.decorations,
  });

  static _Palette of(GameCategory cat) {
    switch (cat) {
      case GameCategory.gallery:
        return const _Palette(
          accent: Color(0xFFE94560), accentLight: Color(0xFFFF7A93),
          accentDark: Color(0xFF9B1B30),
          decorations: ['📸', '🖼️', '🌅', '🎞️', '✨', '🗺️', '🏔️', '🌆'],
        );
      case GameCategory.animals:
        return const _Palette(
          accent: Color(0xFF4CAF50), accentLight: Color(0xFF81C784),
          accentDark: Color(0xFF1B5E20),
          decorations: ['🦁', '🐘', '🦒', '🌿', '🐾', '🦜', '🐢', '🌴'],
        );
    }
  }
}

class _Section {
  final String emoji, name;
  final Color color;
  const _Section(this.emoji, this.name, this.color);

  static List<_Section> of(GameCategory cat) {
    switch (cat) {
      case GameCategory.animals:
        return const [
          _Section('🦁', 'Sabana y Felinos',     Color(0xFFFFCA28)),
          _Section('🐼', 'Osos y Primates',      Color(0xFF66BB6A)),
          _Section('🦅', 'Reino de las Aves',    Color(0xFF42A5F5)),
          _Section('🐋', 'Océano Profundo',      Color(0xFF26C6DA)),
          _Section('🦌', 'Bosques y Praderas',   Color(0xFF8D6E63)),
          _Section('🦋', 'Bichos Increíbles',    Color(0xFFEC407A)),
          _Section('🐎', 'Granja y Montaña',     Color(0xFFA5D6A7)),
          _Section('🐒', 'Rarezas del Mundo',    Color(0xFFFF7043)),
          _Section('🐳', 'Gigantes Marinos',     Color(0xFF4FC3F7)),
          _Section('🦎', 'Reptiles y Cazadores', Color(0xFF9CCC65)),
        ];
      case GameCategory.gallery:
        return const [
          _Section('🌅', 'Primeros Recuerdos', Color(0xFFFF8A65)),
          _Section('👨‍👩‍👧', 'Familia',            Color(0xFFEC407A)),
          _Section('🌿', 'Naturaleza',         Color(0xFF66BB6A)),
          _Section('🏖️', 'Viajes',             Color(0xFF42A5F5)),
          _Section('🎉', 'Celebraciones',      Color(0xFFFFCA28)),
          _Section('🌆', 'Ciudad',             Color(0xFF7E57C2)),
          _Section('🐾', 'Mascotas',           Color(0xFF8D6E63)),
          _Section('🍽️', 'Gastronomía',        Color(0xFFFF7043)),
          _Section('🎨', 'Arte y Cultura',     Color(0xFF26C6DA)),
          _Section('⭐', 'Favoritos',          Color(0xFFFFD700)),
        ];
    }
  }
}

class _NoGlowBehavior extends ScrollBehavior {
  const _NoGlowBehavior();
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) => child;
}