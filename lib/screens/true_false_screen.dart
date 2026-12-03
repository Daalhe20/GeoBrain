import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/quiz_factory.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

/// Cazabulos: verdadero o falso a contrarreloj: 60 s, cada fallo resta 3 s.
class TrueFalseScreen extends StatefulWidget {
  const TrueFalseScreen({super.key});
  @override
  State<TrueFalseScreen> createState() => _TrueFalseScreenState();
}

class _TrueFalseScreenState extends State<TrueFalseScreen> {
  static const _accent   = Color(0xFF26A69A);
  static const _total    = 60.0;
  static const _penalty  = 3.0;

  final _auth = AuthService();
  late QuizFactory _factory;
  late TFStatement _st;
  Timer? _timer;
  double _timeLeft = _total;
  int _score = 0, _answered = 0, _streak = 0, _record = 0;
  bool _started = false, _finished = false;

  // Último resultado, para el aviso bajo la tarjeta
  bool?   _lastOk;
  String? _lastTruth;

  @override
  void initState() {
    super.initState();
    _factory = QuizFactory(null, context.read<LanguageProvider>().loc);
    _st = _factory.statement();
    _auth.getRecord(RecordKeys.trueFalse).then((r) {
      if (mounted) setState(() => _record = r);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _factory = QuizFactory(null, context.read<LanguageProvider>().loc);
      _st = _factory.statement();
      _timeLeft = _total;
      _score = 0; _answered = 0; _streak = 0;
      _lastOk = null; _lastTruth = null;
      _started = true; _finished = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft -= 0.1);
      if (_timeLeft <= 0) { t.cancel(); _end(); }
    });
  }

  void _answer(bool value) {
    if (!_started || _finished) return;
    final ok = value == _st.isTrue;
    ok ? HapticFeedback.selectionClick() : HapticFeedback.heavyImpact();
    setState(() {
      _answered++;
      if (ok) {
        _score++; _streak++;
      } else {
        _streak = 0;
        _timeLeft = (_timeLeft - _penalty).clamp(0.0, _total).toDouble();
      }
      _lastOk = ok;
      _lastTruth = _st.truth;
      _st = _factory.statement();
    });
    if (_timeLeft <= 0) { _timer?.cancel(); _end(); }
  }

  Future<void> _end() async {
    if (_finished) return;
    setState(() { _finished = true; _timeLeft = 0; });
    final isNew = await _auth.saveRecord(RecordKeys.trueFalse, _score);
    if (isNew) _record = _score;
    if (!mounted) return;
    final pct = _answered == 0 ? 0 : (_score * 100 / _answered).round();
    final loc = context.read<LanguageProvider>().loc;
    final again = await showGameOver(context,
      emoji: '🕵️',
      title: loc.modeFakeHunter,
      score: '$_score',
      subtitle: loc.fakeHunterResult,
      accent: _accent, record: _record, newRecord: isNew,
      stats: [
        ('✅', '$_score', loc.statCorrect),
        ('📝', '$_answered', loc.statAnswers),
        ('🎯', '$pct %', loc.statAccuracy),
      ]);
    if (!mounted) return;
    if (again == true) {
      _start();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc   = context.watch<LanguageProvider>().loc;
    final frac  = (_timeLeft / _total).clamp(0.0, 1.0).toDouble();
    final tCol  = frac > 0.5 ? _accent
        : frac > 0.2 ? Geo.yellow : Colors.redAccent;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: _accent,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.modeFakeHunter,
            subtitle: loc.recordValue(_record),
            emoji: '🕵️', accent: _accent,
            actions: [
              if (_streak >= 3) ...[
                GeoChip.emoji('🔥', '$_streak', const Color(0xFFFF7043)),
                const SizedBox(width: 6),
              ],
              GeoChip.emoji('⭐', '$_score', Geo.yellow),
            ]),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _started ? _buildGame(frac, tCol) : _buildIntro(),
          ))),
        ])),
      ),
    );
  }

  Widget _buildIntro() {
    final loc = context.watch<LanguageProvider>().loc;
    return ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      GeoCard(
        accent: _accent,
        padding: const EdgeInsets.all(22),
        child: Column(children: [
          const Text('🕵️', style: TextStyle(fontSize: 54)),
          const SizedBox(height: 10),
          Text(loc.fakeHunterIntroTitle, style: const TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            loc.fakeHunterIntro,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withAlpha(160),
                fontSize: 13.5, height: 1.45)),
          const SizedBox(height: 20),
          GeoButton(label: loc.startBtn, icon: Icons.play_arrow_rounded,
              colors: const [Color(0xFF4DB6AC), _accent, Color(0xFF00695C)],
              onPressed: _start),
        ])),
    ]);
  }

  Widget _buildGame(double frac, Color tCol) {
    final loc = context.watch<LanguageProvider>().loc;
    return Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
    child: Column(children: [
      // Barra de tiempo
      Row(children: [
        Icon(Icons.timer_rounded, color: tCol, size: 18),
        const SizedBox(width: 8),
        Expanded(child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: frac, minHeight: 10,
            backgroundColor: Colors.white.withAlpha(15),
            valueColor: AlwaysStoppedAnimation(tCol)))),
        const SizedBox(width: 8),
        SizedBox(width: 36, child: Text('${_timeLeft.ceil()}s',
            textAlign: TextAlign.right,
            style: TextStyle(color: tCol, fontSize: 14,
                fontWeight: FontWeight.w900))),
      ]),
      const Spacer(),

      // Frase
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (c, a) => ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(a),
            child: FadeTransition(opacity: a, child: c)),
        child: GeoCard(
          key: ValueKey(_st.text + (_st.emoji ?? '')),
          accent: _accent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          child: SizedBox(width: double.infinity, child: Column(children: [
            if (_st.emoji != null) ...[
              Text(_st.emoji!, style: const TextStyle(fontSize: 60)),
              const SizedBox(height: 12),
            ],
            Text(_st.text, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 21,
                    fontWeight: FontWeight.w800, height: 1.3)),
          ])))),
      const SizedBox(height: 14),

      // Aviso del resultado anterior
      SizedBox(
        height: 40,
        child: _lastOk == null
            ? null
            : Text(
                _lastOk! ? '✓ ${loc.correctBang}' : '✗ $_lastTruth',
                textAlign: TextAlign.center,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: _lastOk! ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 13, fontWeight: FontWeight.w700))),
      const Spacer(),

      // Botones
      Row(children: [
        Expanded(child: _bigButton(loc.falseBtn, Icons.close_rounded,
            const [Color(0xFFEF5350), Color(0xFFB71C1C)], () => _answer(false))),
        const SizedBox(width: 12),
        Expanded(child: _bigButton(loc.trueBtn, Icons.check_rounded,
            const [Color(0xFF66BB6A), Color(0xFF1B5E20)], () => _answer(true))),
      ]),
    ]),
  );
  }

  Widget _bigButton(String label, IconData icon, List<Color> colors,
      VoidCallback onTap) => GeoPressable(
    onTap: _finished ? null : onTap,
    child: Container(
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(colors: colors,
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: Colors.white.withAlpha(60)),
        boxShadow: [BoxShadow(color: colors.first.withAlpha(90),
            blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Colors.white, size: 34),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white,
            fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ])));
}