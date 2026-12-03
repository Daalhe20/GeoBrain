import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/quiz_factory.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

/// Espejo: te dan el país y eliges su bandera. 3 vidas.
class ReverseFlagsScreen extends StatefulWidget {
  const ReverseFlagsScreen({super.key});
  @override
  State<ReverseFlagsScreen> createState() => _ReverseFlagsScreenState();
}

class _ReverseFlagsScreenState extends State<ReverseFlagsScreen> {
  static const _accent   = Color(0xFFE91E63);
  static const _maxLives = 3;

  final _auth = AuthService();
  QuizFactory _factory = QuizFactory();
  late QuizQuestion _q;
  int  _score  = 0;
  int  _lives  = _maxLives;
  int  _record = 0;
  int  _answered = 0;
  int? _picked;

  @override
  void initState() {
    super.initState();
    _q = _factory.countryToFlag();
    _auth.getRecord(RecordKeys.reverseFlags).then((r) {
      if (mounted) setState(() => _record = r);
    });
  }

  Future<void> _pick(int i) async {
    if (_picked != null) return;
    final ok = i == _q.correct;
    ok ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _picked = i;
      _answered++;
      if (ok) { _score++; } else { _lives--; }
    });
    await Future.delayed(Duration(milliseconds: ok ? 650 : 1400));
    if (!mounted) return;
    if (_lives <= 0) { _gameOver(); return; }
    setState(() { _q = _factory.countryToFlag(); _picked = null; });
  }

  Future<void> _gameOver() async {
    final isNew = await _auth.saveRecord(RecordKeys.reverseFlags, _score);
    if (isNew) _record = _score;
    if (!mounted) return;
    final again = await showGameOver(context,
      emoji: '🪞',
      title: 'Espejo',
      score: '$_score',
      subtitle: _score == 1 ? 'bandera reconocida' : 'banderas reconocidas',
      accent: _accent, record: _record, newRecord: isNew,
      stats: [
        ('✅', '$_score', 'aciertos'),
        ('📝', '$_answered', 'respuestas'),
        ('🎯', '${_answered == 0 ? 0 : (_score * 100 / _answered).round()} %',
            'precisión'),
      ]);
    if (!mounted) return;
    if (again == true) {
      setState(() {
        _factory = QuizFactory();
        _q = _factory.countryToFlag();
        _score = 0; _answered = 0; _lives = _maxLives; _picked = null;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Geo.bgDeep,
    body: GeoBackground(
      accent: _accent,
      child: SafeArea(child: Column(children: [
        GeoHeader(
          title: 'Espejo',
          subtitle: 'Récord: $_record',
          emoji: '🪞', accent: _accent,
          actions: [
            LivesRow(lives: _lives, max: _maxLives),
            const SizedBox(width: 8),
            GeoChip.emoji('⭐', '$_score', Geo.yellow),
          ]),
        Expanded(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: QuizQuestionView(
                  key: ValueKey(_q.subject + _q.options.join()),
                  q: _q, picked: _picked, accent: _accent, onPick: _pick)),
            ]),
        ))),
      ])),
    ),
  );
}