import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/world_market_data.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';

// ── GeoMemory generic chrome — only neutral bg/card colors change.
// World Market identity colors (blue gradients, orange streak, gold record)
// are kept 100% intact.
const _kBgDeep = Color(0xFF07101E); // scaffold bg
const _kBgCard = Color(0xFF0D1C2E); // header / dialog bg
const _kBorder = Color(0xFF1A3A5C); // subtle borders

class WorldMarketScreen extends StatefulWidget {
  const WorldMarketScreen({super.key});
  @override State<WorldMarketScreen> createState() => _WorldMarketScreenState();
}

class _WorldMarketScreenState extends State<WorldMarketScreen>
    with TickerProviderStateMixin {

  late WMCountry _left;
  late WMCountry _right;
  late bool _askMore;

  int  _streak  = 0;
  int  _record  = 0;
  bool _answered = false;
  bool _correct  = false;
  bool _showPop  = false;
  int? _chosen;

  int _moreCount = 0;
  int _lessCount = 0;

  final _rng = math.Random();
  final Set<String> _usedNames = {};

  late AnimationController _bgCtrl;
  late AnimationController _slideCtrl;
  late AnimationController _resultCtrl;
  late AnimationController _pulseCtrl;

  String? _uid;

  @override
  void initState() {
    super.initState();
    _bgCtrl    = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat(reverse: true);
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _resultCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _uid = FirebaseAuth.instance.currentUser?.uid;
    _loadRecord();
    _startGame();
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _slideCtrl.dispose();
    _resultCtrl.dispose(); _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecord() async {
    if (_uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(_uid).get();
    final data = doc.data() ?? {};
    if (mounted) setState(() => _record = (data['worldMarketRecord'] as int?) ?? 0);
  }

  Future<void> _saveRecord(int r) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(_uid).set(
        {'worldMarketRecord': r}, SetOptions(merge: true));
  }

  WMCountry _pick({String? exclude}) {
    final pool = kWMCountries.where(
        (c) => c.name != exclude && !_usedNames.contains(c.name)).toList();
    if (pool.isEmpty) {
      _usedNames.clear();
      return kWMCountries[_rng.nextInt(kWMCountries.length)];
    }
    return pool[_rng.nextInt(pool.length)];
  }

  bool _nextAskMore() {
    if (_moreCount >= 2) { _moreCount = 0; _lessCount++; return false; }
    if (_lessCount >= 2) { _lessCount = 0; _moreCount++; return true; }
    final v = _rng.nextBool();
    if (v) _moreCount++; else _lessCount++;
    return v;
  }

  void _startGame() {
    _usedNames.clear();
    _moreCount = 0; _lessCount = 0;
    final a = _pick();
    WMCountry b;
    do { b = _pick(exclude: a.name); } while (b.population == a.population);
    _usedNames.add(a.name); _usedNames.add(b.name);
    setState(() {
      _left = a; _right = b;
      _askMore  = _nextAskMore();
      _answered = false; _correct = false;
      _showPop  = false; _chosen  = null;
    });
    _slideCtrl.forward(from: 0);
  }

  void _nextRound(WMCountry winner) {
    WMCountry next;
    do { next = _pick(exclude: winner.name); } while (next.population == winner.population);
    _usedNames.add(next.name);
    setState(() {
      _left = winner; _right = next;
      _askMore  = _nextAskMore();
      _answered = false; _correct = false;
      _showPop  = false; _chosen  = null;
    });
    _slideCtrl.forward(from: 0);
  }

  void _onTap(int side) {
    if (_answered) return;
    HapticFeedback.mediumImpact();
    final chosen = side == 0 ? _left : _right;
    final other  = side == 0 ? _right : _left;
    final ok = _askMore
        ? chosen.population >= other.population
        : chosen.population <= other.population;

    _resultCtrl.forward(from: 0);
    setState(() { _answered = true; _correct = ok; _chosen = side; });

    Future.delayed(const Duration(milliseconds: 500),
        () { if (mounted) setState(() => _showPop = true); });

    if (ok) {
      _streak++;
      if (_streak > _record) { _record = _streak; _saveRecord(_record); }
      Future.delayed(const Duration(milliseconds: 1800),
          () { if (mounted) _nextRound(chosen); });
    } else {
      final wasRecord = _streak > _record;
      if (wasRecord) { _record = _streak; _saveRecord(_record); }
      Future.delayed(const Duration(milliseconds: 1900),
          () { if (mounted) _showGameOver(wasRecord); });
    }
  }

  void _showGameOver(bool isNewRecord) {
    final finalStreak = _streak;
    setState(() => _streak = 0);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withAlpha(170),
      builder: (_) => _GameOverDialog(
        streak: finalStreak, record: _record,
        isNewRecord: isNewRecord,
        left: _left, right: _right, askMore: _askMore,
        onRetry: () { Navigator.pop(context); _startGame(); },
        onExit:  () { Navigator.pop(context); Navigator.pop(context); },
      ));
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
    backgroundColor: _kBgDeep,
    body: AnimatedBuilder(
      animation: _bgCtrl,
      builder: (_, __) => Stack(children: [
        CustomPaint(
            painter: _WMBgPainter(_bgCtrl.value),
            child: const SizedBox.expand()),
        SafeArea(child: Column(children: [
          _buildHeader(),
          Expanded(child: _buildGame()),
        ])),
      ])));
  }

  /// Textos en el idioma elegido (build se suscribe con watch).
  AppLocalizations get _l => context.read<LanguageProvider>().loc;

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: BoxDecoration(
      // GeoMemory card instead of pure black
      color: _kBgCard,
      border: Border(bottom: BorderSide(color: _kBorder))),
    child: Row(children: [
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(width: 36, height: 36,
          decoration: BoxDecoration(
              color: Colors.white.withAlpha(8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kBorder)),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white54, size: 14))),
      const SizedBox(width: 12),
      const Text('📊', style: TextStyle(fontSize: 20)),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WORLD MARKET', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.5)),
        Text(_l.guessPopulation,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ]),
      const Spacer(),
      // Streak chip — naranja (identidad World Market)
      _headerChip('🔥', '$_streak', const Color(0xFFFF6D00)),
      const SizedBox(width: 8),
      // Record chip — dorado
      _headerChip('🏆', '$_record', const Color(0xFFFFD600)),
    ]));

  Widget _headerChip(String e, String v, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: c.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withAlpha(80))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(e, style: const TextStyle(fontSize: 13)),
      const SizedBox(width: 4),
      Text(v, style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w900)),
    ]));

  // ── Juego ─────────────────────────────────────────────────────────────────
  Widget _buildGame() => Column(children: [
    // Pregunta — identidad World Market (gradiente azul oscuro), sin cambio
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) {
          final glow = 0.4 + _pulseCtrl.value * 0.6;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF1A237E), Color(0xFF0D47A1)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF42A5F5).withAlpha(
                      (glow * 180).toInt()),
                  width: 1.5),
              boxShadow: [BoxShadow(
                  color: const Color(0xFF42A5F5).withAlpha(
                      (glow * 60).toInt()),
                  blurRadius: 16)]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(_askMore ? '📈' : '📉',
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text(
                _askMore ? _l.whichMore : _l.whichFewer,
                style: const TextStyle(color: Colors.white, fontSize: 15,
                    fontWeight: FontWeight.w900),
                textAlign: TextAlign.center),
            ]));
        })),

    Expanded(child: SlideTransition(
      position: Tween<Offset>(
              begin: const Offset(0, 0.05), end: Offset.zero)
          .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(children: [
          Expanded(child: _buildCard(0, _left)),
          _vsChip(),
          Expanded(child: _buildCard(1, _right)),
        ])))),
  ]);

  Widget _vsChip() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A237E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF42A5F5).withAlpha(100)),
        boxShadow: [BoxShadow(
            color: const Color(0xFF42A5F5).withAlpha(40), blurRadius: 12)]),
      child: const Text('VS', style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 2))));

  Widget _buildCard(int side, WMCountry country) {
    final isChosen = _chosen == side;
    Color borderColor = Colors.white.withAlpha(25);
    Color bgColor     = Colors.white.withAlpha(10);
    if (_answered && isChosen) {
      borderColor = _correct ? const Color(0xFF4CAF50) : const Color(0xFFE53935);
      bgColor     = _correct ? const Color(0xFF1B5E20) : const Color(0xFF7F0000);
    }
    return GestureDetector(
      onTap: _answered ? null : () => _onTap(side),
      child: AnimatedBuilder(
        animation: _resultCtrl,
        builder: (_, __) {
          double scale = 1.0;
          if (_answered && isChosen) {
            scale = 1.0 + CurvedAnimation(
                    parent: _resultCtrl, curve: Curves.elasticOut).value *
                (_correct ? 0.025 : -0.015);
          }
          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: double.infinity,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                    color: borderColor,
                    width: _answered && isChosen ? 2.5 : 1),
                boxShadow: _answered && isChosen
                    ? [BoxShadow(
                        color: (_correct
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFFE53935))
                            .withAlpha(90),
                        blurRadius: 28, offset: const Offset(0, 8))]
                    : []),
              child: Stack(children: [
                Positioned(right: -20, top: -20, child: Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        color: Colors.white.withAlpha(5)))),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Row(children: [
                    Text(country.flag, style: const TextStyle(fontSize: 56)),
                    const SizedBox(width: 18),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_l.countryL(country.name), style: const TextStyle(
                            color: Colors.white, fontSize: 22,
                            fontWeight: FontWeight.w900),
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(_l.continentName(country.continent), style: TextStyle(
                            color: Colors.white.withAlpha(110), fontSize: 12)),
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          child: _showPop
                              ? _popBadge(country.populationFormatted,
                                  isChosen && _correct)
                              : _hiddenBadge()),
                      ])),
                    if (_answered && isChosen)
                      AnimatedScale(
                        scale: _resultCtrl.value,
                        duration: const Duration(milliseconds: 300),
                        child: Text(_correct ? '✅' : '❌',
                            style: const TextStyle(fontSize: 34))),
                  ])),
              ])));
        }));
  }

  Widget _hiddenBadge() => Container(
    key: const ValueKey('hidden'),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(22))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('👥', style: TextStyle(fontSize: 13)),
      const SizedBox(width: 5),
      Text('??? ${_l.inhabShort}',
          style: const TextStyle(color: Colors.white38, fontSize: 12)),
    ]));

  Widget _popBadge(String pop, bool highlight) => Container(
    key: ValueKey(pop),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: highlight ? const Color(0xFF1B5E20) : Colors.white.withAlpha(18),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
          color: highlight ? const Color(0xFF4CAF50) : Colors.white.withAlpha(35))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('👥', style: TextStyle(fontSize: 13)),
      const SizedBox(width: 5),
      Text(pop, style: TextStyle(
          color: highlight ? Colors.greenAccent : Colors.white,
          fontSize: 13, fontWeight: FontWeight.w900)),
    ]));
}

// ── Game Over Dialog ─────────────────────────────────────────────────────────
class _GameOverDialog extends StatefulWidget {
  final int streak, record;
  final bool isNewRecord, askMore;
  final WMCountry left, right;
  final VoidCallback onRetry, onExit;
  const _GameOverDialog({
      required this.streak, required this.record,
      required this.isNewRecord, required this.askMore,
      required this.left, required this.right,
      required this.onRetry, required this.onExit});
  @override State<_GameOverDialog> createState() => _GameOverDialogState();
}

class _GameOverDialogState extends State<_GameOverDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 500));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final moreCountry = widget.left.population >= widget.right.population
        ? widget.left : widget.right;
    final lessCountry = widget.left.population <= widget.right.population
        ? widget.left : widget.right;
    final correctWas  = widget.askMore ? moreCountry : lessCountry;
    final loc         = context.watch<LanguageProvider>().loc;

    return Center(child: ScaleTransition(
      scale: _scale,
      child: Material(
        color: Colors.transparent,
        child: DefaultTextStyle(
          style: const TextStyle(
              decoration: TextDecoration.none, color: Colors.white),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 22),
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              // GeoMemory card bg (was #0E0E25 purple-dark)
              color: _kBgCard,
              borderRadius: BorderRadius.circular(28),
              // Game over border stays red — it's a meaningful signal
              border: Border.all(
                  color: Colors.redAccent.withAlpha(130), width: 1.5),
              boxShadow: [BoxShadow(
                  color: Colors.redAccent.withAlpha(50), blurRadius: 32)]),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('💀', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 8),
              Text(loc.gameOverBang, style: const TextStyle(color: Colors.white,
                  fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 6),

              // Respuesta correcta
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                decoration: BoxDecoration(
                    color: Colors.white.withAlpha(8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _kBorder)),
                child: Column(children: [
                  Text(loc.correctAnswerWas,
                      style: TextStyle(
                          color: Colors.white.withAlpha(140), fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(correctWas.flag,
                        style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 8),
                    Flexible(child: Text(loc.countryL(correctWas.name),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                        color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w900))),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: const Color(0xFF1565C0),
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(correctWas.populationFormatted,
                          style: const TextStyle(color: Colors.white,
                              fontSize: 12, fontWeight: FontWeight.w900))),
                  ]),
                ])),

              const SizedBox(height: 14),

              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _stat('🔥', loc.streakWord, '${widget.streak}'),
                const SizedBox(width: 32),
                _stat('🏆', loc.recordWord, '${widget.record}'),
              ]),

              if (widget.isNewRecord) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8F00)]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(
                        color: Colors.amber.withAlpha(100), blurRadius: 16)]),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('🥇', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text(loc.newRecordBang, style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900, fontSize: 14,
                        letterSpacing: 1)),
                  ])),
              ],

              const SizedBox(height: 22),

              // Botón revancha — identidad WM (azul oscuro), sin cambio
              _btn('🔄  ${loc.rematchBtn}', const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
                  widget.onRetry),
              const SizedBox(height: 10),
              // Botón salir — GeoMemory card gradient
              _btn('🏠  ${loc.backToMenu}', LinearGradient(
                  colors: [_kBgCard, const Color(0xFF071525)]),
                  widget.onExit),
            ]))))));
  }

  Widget _stat(String e, String l, String v) => Column(children: [
    Text(e, style: const TextStyle(fontSize: 24)),
    Text(v, style: const TextStyle(color: Colors.white, fontSize: 26,
        fontWeight: FontWeight.w900)),
    Text(l, style: const TextStyle(color: Colors.white54, fontSize: 11)),
  ]);

  Widget _btn(String label, Gradient grad, VoidCallback fn) =>
      GestureDetector(onTap: fn, child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(gradient: grad,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(
                color: Colors.black.withAlpha(60),
                blurRadius: 8, offset: const Offset(0, 4))]),
        child: Text(label, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.w800, fontSize: 15))));
}

// ── Fondo animado — paleta GeoMemory ────────────────────────────────────────
class _WMBgPainter extends CustomPainter {
  final double t;
  _WMBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Base → GeoMemory deep blue
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = _kBgDeep);

    // Estrellas — sin cambio
    final rng = math.Random(55);
    for (int i = 0; i < 100; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 0.4 + rng.nextDouble() * 1.3;
      final b = math.sin((t * 2.5 + i * 0.7) * math.pi) * 0.35 + 0.65;
      canvas.drawCircle(Offset(x, y), r,
          Paint()..color = Colors.white.withAlpha((b * 160).round()));
    }

    // Nebulosas — World Market identity (azul marino), sin cambio
    for (final nb in [
      (0.15, 0.10, 180.0, const Color(0xFF0D47A1), 30),
      (0.85, 0.20, 150.0, const Color(0xFF1A237E), 22),
      (0.50, 0.80, 200.0, const Color(0xFF006064), 20),
    ]) {
      final cx = nb.$1; final cy = nb.$2; final cr = nb.$3;
      final col = nb.$4; final al = nb.$5;
      final dx = math.sin(t * math.pi * 2 + cx * 5) * 20.0;
      final dy = math.cos(t * math.pi * 2 + cy * 4) * 15.0;
      final c  = Offset(cx * size.width + dx, cy * size.height + dy);
      canvas.drawCircle(c, cr as double, Paint()
        ..shader = RadialGradient(colors: [
          (col as Color).withAlpha(al as int), Colors.transparent])
            .createShader(Rect.fromCircle(center: c, radius: cr)));
    }
  }

  @override bool shouldRepaint(_WMBgPainter o) => o.t != t;
}