import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/quiz_factory.dart';
import '../widgets/coin_emoji.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

/// Reto diario: 10 preguntas iguales para todos, una partida al día.
/// 100 puntos por acierto + hasta 75 de bonus por rapidez.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});
  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

enum _Phase { loading, intro, playing, result }

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  static const _accent  = Color(0xFF7C4DFF);
  static const _qTime   = 15.0;

  final _auth = AuthService();
  _Phase _phase = _Phase.loading;
  DailyStatus? _status;

  late List<QuizQuestion> _questions;
  int _index = 0, _score = 0, _correct = 0;
  int? _picked;
  double _timeLeft = _qTime;
  Timer? _timer;
  int _lastPoints = 0;
  late Future<List<Map<String, dynamic>>> _ranking;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final st = await _auth.getDailyStatus();
    if (!mounted) return;
    setState(() {
      _status = st;
      _phase  = st.playedToday ? _Phase.result : _Phase.intro;
      if (st.playedToday) _ranking = _auth.getDailyRankings();
    });
  }

  void _start() {
    _questions = QuizFactory(AuthService.todaySeed).dailySet();
    setState(() {
      _phase = _Phase.playing;
      _index = 0; _score = 0; _correct = 0; _picked = null;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _qTime;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft -= 0.1);
      if (_timeLeft <= 0) { t.cancel(); _pick(-1); }
    });
  }

  Future<void> _pick(int i) async {
    if (_picked != null) return;
    _timer?.cancel();
    final q  = _questions[_index];
    final ok = i == q.correct;
    ok ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    final pts = ok ? 100 + (_timeLeft.clamp(0.0, _qTime) * 5).round() : 0;
    setState(() {
      _picked = i;
      _lastPoints = pts;
      if (ok) { _correct++; _score += pts; }
    });
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (_index == _questions.length - 1) {
      _finish();
    } else {
      setState(() { _index++; _picked = null; });
      _startTimer();
    }
  }

  Future<void> _finish() async {
    setState(() => _phase = _Phase.loading);
    final st = await _auth.saveDaily(_score, _correct);
    if (!mounted) return;
    setState(() {
      _status  = st;
      _ranking = _auth.getDailyRankings();
      _phase   = _Phase.result;
    });
  }

  String get _dateLabel {
    const months = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
        'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
    final n = DateTime.now();
    return '${n.day} de ${months[n.month - 1]}';
  }

  String get _nextIn {
    final now  = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    final d    = next.difference(now);
    return '${d.inHours} h ${d.inMinutes % 60} min';
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _phase != _Phase.playing,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _phase == _Phase.playing) _confirmExit();
    },
    child: Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: _accent,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: 'Reto diario',
            subtitle: _dateLabel,
            icon: Icons.event_available_rounded, accent: _accent,
            actions: [
              if (_phase == _Phase.playing)
                GeoChip.emoji('⭐', '$_score', Geo.yellow)
              else if ((_status?.streak ?? 0) > 0)
                GeoChip.emoji('🔥',
                    '${_status!.streak} ${_status!.streak == 1 ? 'día' : 'días'}',
                    const Color(0xFFFF7043)),
            ]),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: switch (_phase) {
              _Phase.loading => const Center(
                  child: CircularProgressIndicator(color: _accent)),
              _Phase.intro   => _buildIntro(),
              _Phase.playing => _buildPlaying(),
              _Phase.result  => _buildResult(),
            },
          ))),
        ])),
      ),
    ),
  );

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Geo.bgCard,
        title: const Text('¿Abandonar el reto?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Solo puedes jugar una vez al día. Si sales ahora, se guardará '
            'la puntuación que llevas.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Seguir jugando')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salir',
                  style: TextStyle(color: Colors.redAccent))),
        ]));
    if (leave == true && mounted) {
      _timer?.cancel();
      await _auth.saveDaily(_score, _correct);
      if (mounted) Navigator.pop(context);
    }
  }

  // ── Introducción ───────────────────────────────────────────────────────────
  Widget _buildIntro() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      GeoAppear(child: GeoCard(
        accent: _accent,
        padding: const EdgeInsets.all(22),
        child: Column(children: [
          Container(
            width: 76, height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _accent.withAlpha(40),
              border: Border.all(color: _accent.withAlpha(150), width: 2)),
            child: const Icon(Icons.calendar_month_rounded,
                color: Colors.white, size: 38)),
          const SizedBox(height: 8),
          Text('Reto del $_dateLabel', textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 22,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('Las mismas 10 preguntas para todos los jugadores.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withAlpha(150),
                  fontSize: 13)),
          const SizedBox(height: 18),
          _rule('❓', '10 preguntas variadas: banderas, capitales, '
              'población, monedas e idiomas'),
          _rule('⏱️', '15 segundos por pregunta'),
          _rule('⭐', '100 puntos por acierto + bonus por rapidez'),
          _rule('🪙', '1 moneda por cada acierto'),
          _rule('⚠️', 'Solo una partida al día'),
          const SizedBox(height: 20),
          GeoButton(label: 'Empezar el reto',
              icon: Icons.play_arrow_rounded,
              colors: const [Color(0xFFB388FF), _accent, Color(0xFF4527A0)],
              onPressed: _start),
        ]))),
      if ((_status?.streak ?? 0) > 0) ...[
        const SizedBox(height: 14),
        GeoCard(child: Row(children: [
          const Text('🔥', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(child: Text(
            'Llevas ${_status!.streak} '
            '${_status!.streak == 1 ? 'día' : 'días'} seguidos. '
            '¡No rompas la racha!',
            style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.w700))),
        ])),
      ],
    ]);

  Widget _rule(String emoji, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(
          color: Colors.white.withAlpha(190), fontSize: 13.5))),
    ]));

  // ── Partida ────────────────────────────────────────────────────────────────
  Widget _buildPlaying() {
    final q    = _questions[_index];
    final frac = (_timeLeft / _qTime).clamp(0.0, 1.0).toDouble();
    final tCol = frac > 0.5 ? _accent
        : frac > 0.25 ? Geo.yellow : Colors.redAccent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        Row(children: [
          Text('Pregunta ${_index + 1}/10', style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900)),
          const Spacer(),
          if (_picked != null)
            Text(_lastPoints > 0 ? '+$_lastPoints' : '+0',
                style: TextStyle(
                    color: _lastPoints > 0
                        ? Colors.greenAccent : Colors.redAccent,
                    fontWeight: FontWeight.w900, fontSize: 16))
          else
            Text('${_timeLeft.ceil()}s', style: TextStyle(color: tCol,
                fontWeight: FontWeight.w900, fontSize: 16)),
        ]),
        const SizedBox(height: 8),
        // Progreso de preguntas
        Row(children: List.generate(10, (i) => Expanded(child: Container(
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: i < _index
                ? _accent
                : i == _index ? tCol : Colors.white.withAlpha(20)),
        )))),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: frac, minHeight: 4,
            backgroundColor: Colors.white.withAlpha(12),
            valueColor: AlwaysStoppedAnimation(tCol))),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: QuizQuestionView(
            key: ValueKey(_index),
            q: q, picked: _picked, accent: _accent, onPick: _pick)),
      ]);
  }

  // ── Resultado + ranking del día ───────────────────────────────────────────
  Widget _buildResult() {
    final st   = _status!;
    final myUid = FirebaseAuth.instance.currentUser?.uid;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        GeoAppear(child: GeoCard(
          accent: _accent,
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            const Text('🎯', style: TextStyle(fontSize: 50)),
            const SizedBox(height: 6),
            const Text('Reto de hoy completado', style: TextStyle(
                color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text('${st.score}', style: const TextStyle(color: _accent,
                fontSize: 52, fontWeight: FontWeight.w900, height: 1)),
            Text('puntos · ${st.correct}/10 aciertos', style: TextStyle(
                color: Colors.white.withAlpha(150), fontSize: 13)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8,
                alignment: WrapAlignment.center, children: [
              GeoChip.emoji('🔥', 'Racha ${st.streak}',
                  const Color(0xFFFF7043)),
              GeoChip.emoji('🏆', 'Mejor ${st.best}', Geo.yellow),
              if (st.coinsEarned > 0)
                GeoChip(leading: const CoinEmoji(size: 13),
                    label: '+${st.coinsEarned}', color: Geo.yellow),
            ]),
            const SizedBox(height: 14),
            Text('Nuevo reto en $_nextIn', style: TextStyle(
                color: Colors.white.withAlpha(110), fontSize: 12)),
          ]))),
        const SizedBox(height: 20),
        const GeoSectionTitle('Ranking de hoy', color: _accent),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _ranking,
          builder: (ctx, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator(
                    color: _accent)));
            }
            final list = snap.data!;
            if (list.isEmpty) {
              return Text('Todavía no ha jugado nadie hoy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withAlpha(120)));
            }
            return Column(children: [
              for (int i = 0; i < list.length; i++)
                _rankRow(i + 1, list[i], list[i]['uid'] == myUid),
            ]);
          }),
      ]);
  }

  Widget _rankRow(int pos, Map<String, dynamic> u, bool me) {
    final name  = (u['username'] as String?) ?? '?';
    final score = (u['dailyScore'] as int?) ?? 0;
    final medal = pos == 1 ? '🥇' : pos == 2 ? '🥈' : pos == 3 ? '🥉' : '#$pos';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: me ? _accent.withAlpha(40) : Geo.bgCard.withAlpha(230),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: me ? _accent : Geo.border,
            width: me ? 1.8 : 1)),
      child: Row(children: [
        SizedBox(width: 36, child: Text(medal, style: TextStyle(
            fontSize: pos <= 3 ? 20 : 13, color: Colors.white54,
            fontWeight: FontWeight.w900))),
        Expanded(child: Text(me ? '$name (tú)' : name,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: me ? const Color(0xFFB388FF) : Colors.white,
                fontWeight: FontWeight.w800))),
        Text('$score', style: const TextStyle(color: Geo.yellow,
            fontWeight: FontWeight.w900, fontSize: 15)),
      ]));
  }
}