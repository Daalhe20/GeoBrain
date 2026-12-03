import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/quiz_factory.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

/// Modo de preguntas con 3 vidas, reutilizable.
/// Se usa para «Fronteras», «Pasaporte» y «Siluetas».
class LivesQuizScreen extends StatefulWidget {
  /// Textos traducidos: se resuelven con el idioma actual.
  final String Function(AppLocalizations l) title, subtitle, unit;
  final String emoji, recordKey;
  final Color accent;
  final QuizQuestion Function(QuizFactory f) next;

  const LivesQuizScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.recordKey,
    required this.unit,
    required this.accent,
    required this.next,
  });

  /// 🧭 Fronteras: ¿qué país tiene frontera con X?
  factory LivesQuizScreen.neighbors() => LivesQuizScreen(
    title: (l) => l.modeBorders,
    subtitle: (l) => l.modeBordersSub,
    emoji: '🧭',
    recordKey: RecordKeys.neighbors,
    unit: (l) => l.statCorrect,
    accent: const Color(0xFF8D6E63),
    next: (f) => f.neighbor(),
  );

  /// 🛂 Pasaporte: monedas e idiomas.
  factory LivesQuizScreen.currencyLanguage() => LivesQuizScreen(
    title: (l) => l.modePassport,
    subtitle: (l) => l.modePassportSub,
    emoji: '🛂',
    recordKey: RecordKeys.currencyLang,
    unit: (l) => l.statCorrect,
    accent: const Color(0xFFFFB300),
    next: (f) => f.currencyOrLanguage(),
  );

  /// 🗾 Siluetas: adivina el país por su forma.
  factory LivesQuizScreen.silhouettes() => LivesQuizScreen(
    title: (l) => l.modeSilhouettes,
    subtitle: (l) => l.modeSilhouettesSub,
    emoji: '🗾',
    recordKey: RecordKeys.silhouettes,
    unit: (l) => l.silhouettesRecognized,
    accent: const Color(0xFF26C6DA),
    next: (f) => f.silhouette(),
  );

  @override
  State<LivesQuizScreen> createState() => _LivesQuizScreenState();
}

class _LivesQuizScreenState extends State<LivesQuizScreen> {
  static const _maxLives = 3;

  final _auth = AuthService();
  late QuizFactory _factory;
  late QuizQuestion _q;
  int  _score = 0, _lives = _maxLives, _record = 0, _streak = 0;
  int  _answered = 0, _bestStreak = 0;
  int? _picked;

  @override
  void initState() {
    super.initState();
    _factory = QuizFactory(null, context.read<LanguageProvider>().loc);
    _q = widget.next(_factory);
    _auth.getRecord(widget.recordKey).then((r) {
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
      if (ok) {
        _score++; _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _lives--; _streak = 0;
      }
    });
    // Tras fallar damos más tiempo para leer la explicación
    await Future.delayed(Duration(milliseconds: ok ? 700 : 2000));
    if (!mounted) return;
    if (_lives <= 0) { _gameOver(); return; }
    setState(() { _q = widget.next(_factory); _picked = null; });
  }

  Future<void> _gameOver() async {
    final isNew = await _auth.saveRecord(widget.recordKey, _score);
    if (isNew) _record = _score;
    if (!mounted) return;
    final loc = context.read<LanguageProvider>().loc;
    final again = await showGameOver(context,
      emoji: widget.emoji,
      title: widget.title(loc),
      score: '$_score',
      subtitle: widget.unit(loc),
      accent: widget.accent, record: _record, newRecord: isNew,
      stats: [
        ('✅', '$_score', loc.statCorrect),
        ('🔥', '$_bestStreak', loc.statBestStreak),
        ('🎯', '${_answered == 0 ? 0 : (_score * 100 / _answered).round()} %',
            loc.statAccuracy),
      ]);
    if (!mounted) return;
    if (again == true) {
      setState(() {
        _factory = QuizFactory(null, loc);
        _q = widget.next(_factory);
        _score = 0; _streak = 0; _answered = 0; _bestStreak = 0;
        _lives = _maxLives; _picked = null;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return Scaffold(
    backgroundColor: Geo.bgDeep,
    body: GeoBackground(
      accent: widget.accent,
      child: SafeArea(child: Column(children: [
        GeoHeader(
          title: widget.title(loc),
          subtitle: loc.recordValue(_record),
          emoji: widget.emoji, accent: widget.accent,
          actions: [
            LivesRow(lives: _lives, max: _maxLives),
            const SizedBox(width: 8),
            GeoChip.emoji(_streak >= 3 ? '🔥' : '⭐', '$_score', Geo.yellow),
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
                  q: _q, picked: _picked, accent: widget.accent,
                  onPick: _pick)),
            ]),
        ))),
      ])),
    ),
  );
  }
}