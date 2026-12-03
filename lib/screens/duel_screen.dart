import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/world_data.dart';
import '../screens/trivia_screen.dart';
import '../services/duel_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/geo_ui.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep   = Color(0xFF07101E);
const _kBgCard   = Color(0xFF0D1C2E);
const _kBgBar    = Color(0xFF091525);
const _kBorder   = Color(0xFF1A3A5C);
const _kAccent   = Color(0xFF1A7FD4);
const _kAccentD  = Color(0xFF0D5EA0);
const _kYellow   = Color(0xFFFFC107);
const _kFlags    = Color(0xFFFF6B35);
const _kCapitals = Color(0xFF00D4AA);
// ─────────────────────────────────────────────────────────────────────────────

class DuelScreen extends StatefulWidget {
  final String     duelId;
  final bool       isChallenger;
  final TriviaMode mode;

  const DuelScreen({
    super.key,
    required this.duelId,
    required this.isChallenger,
    required this.mode,
  });

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> with TickerProviderStateMixin {

  final _svc = DuelService();
  StreamSubscription? _duelSub;

  Map<String, dynamic> _data = {};
  bool _myAnswered    = false;
  bool _bothAnswered  = false;
  int? _myAnswerIdx;
  bool _waitingAdvance = false;
  bool _navigated = false;

  static const _timerSec = 12.0;
  double _timeLeft = _timerSec;
  Timer? _ticker;

  late AnimationController _slideCtrl;
  late AnimationController _revealCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double>   _shakeAnim;

  int _lastQuestion = -1;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 350));
    _revealCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 500));
    _shakeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 450));
    _shakeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));
    _duelSub = _svc.duelStream(widget.duelId).listen(_onDuelUpdate);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _duelSub?.cancel();
    _slideCtrl.dispose();
    _revealCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _onDuelUpdate(DocumentSnapshot snap) async {
    if (!snap.exists || !mounted) return;
    final data    = snap.data() as Map<String, dynamic>;
    final status  = data['status'] as String? ?? 'active';
    final currentQ = (data['currentQuestion'] as int?) ?? 0;

    if (status == 'finished' && !_navigated) {
      _navigated = true;
      _ticker?.cancel();
      if (mounted) {
        Navigator.pushReplacement(context, PageRouteBuilder(
          pageBuilder: (_, a, __) => DuelResultScreen(
              data: data, isChallenger: widget.isChallenger),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ));
      }
      return;
    }

    if (status == 'cancelled' && !_navigated) {
      _navigated = true;
      _ticker?.cancel();
      if (mounted) {
        final loc = context.read<LanguageProvider>().loc;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(loc.duelCancelled)));
      }
      return;
    }

    final cAnswered   = data['challengerAnswered'] as bool? ?? false;
    final dAnswered   = data['challengedAnswered'] as bool? ?? false;
    final bothAnswered = cAnswered && dAnswered;

    if (currentQ != _lastQuestion) {
      _lastQuestion = currentQ;
      setState(() {
        _data           = data;
        _myAnswered     = false;
        _bothAnswered   = false;
        _myAnswerIdx    = null;
        _waitingAdvance = false;
        _timeLeft       = _timerSec;
      });
      _slideCtrl.forward(from: 0);
      _startTimer();
      return;
    }

    if (bothAnswered && !_bothAnswered) {
      _ticker?.cancel();
      _revealCtrl.forward(from: 0);
      setState(() { _data = data; _bothAnswered = true; });
      if (widget.isChallenger && !_waitingAdvance) {
        _waitingAdvance = true;
        await Future.delayed(const Duration(milliseconds: 1400));
        if (mounted) await _svc.advanceQuestion(widget.duelId, data);
      }
      return;
    }

    setState(() => _data = data);
  }

  void _startTimer() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft -= 0.05);
      if (_timeLeft <= 0) {
        t.cancel();
        _timeLeft = 0;
        if (!_myAnswered) _onTimeout();
      }
    });
  }

  void _onTimeout() {
    if (_myAnswered) return;
    HapticFeedback.heavyImpact();
    _shakeCtrl.forward(from: 0);
    _submitAnswer(-1);
  }

  void _onTap(int optIdx) {
    if (_myAnswered || _bothAnswered) return;
    _ticker?.cancel();
    HapticFeedback.mediumImpact();
    setState(() { _myAnswered = true; _myAnswerIdx = optIdx; });
    _submitAnswer(optIdx);
  }

  Future<void> _submitAnswer(int idx) async {
    await _svc.submitAnswer(widget.duelId, idx, widget.isChallenger);
  }

  bool  get _isFlags    => widget.mode == TriviaMode.flags;
  Color get _modeAccent => _isFlags ? _kFlags : _kCapitals;

  String get _myName => widget.isChallenger
      ? (_data['challengerName'] as String? ?? 'Tú')
      : (_data['challengedName'] as String? ?? 'Tú');
  String get _opName => widget.isChallenger
      ? (_data['challengedName'] as String? ?? 'Rival')
      : (_data['challengerName'] as String? ?? 'Rival');
  int get _myScore => widget.isChallenger
      ? ((_data['challengerScore'] as int?) ?? 0)
      : ((_data['challengedScore'] as int?) ?? 0);
  int get _opScore => widget.isChallenger
      ? ((_data['challengedScore'] as int?) ?? 0)
      : ((_data['challengerScore'] as int?) ?? 0);
  int get _myStreak => widget.isChallenger
      ? ((_data['challengerStreak'] as int?) ?? 0)
      : ((_data['challengedStreak'] as int?) ?? 0);
  bool get _opAnswered => widget.isChallenger
      ? ((_data['challengedAnswered'] as bool?) ?? false)
      : ((_data['challengerAnswered'] as bool?) ?? false);
  int? get _opAnswerIdx => _bothAnswered
      ? (widget.isChallenger
          ? (_data['challengedAnswer'] as int?)
          : (_data['challengerAnswer'] as int?))
      : null;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;

    if (_data.isEmpty) {
      return Scaffold(backgroundColor: _kBgDeep,
          body: Center(child: CircularProgressIndicator(color: _modeAccent)));
    }
    final questions = _data['questions'] as List? ?? [];
    final currentQ  = (_data['currentQuestion'] as int?) ?? 0;
    if (currentQ >= questions.length) {
      return Scaffold(backgroundColor: _kBgDeep,
          body: Center(child: CircularProgressIndicator(color: _modeAccent)));
    }

    final q          = Map<String, dynamic>.from(questions[currentQ] as Map);
    final countryIdx = q['countryIdx'] as int;
    final opts       = List<int>.from(q['options'] as List);
    final correctOpt = q['correctOpt'] as int;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _kBgDeep,
        body: GeoBackground(accent: _modeAccent, showCompass: false,
          child: SafeArea(
          child: Column(children: [
            _buildTopBar(currentQ, questions.length, loc),
            Expanded(
              child: FadeTransition(
                opacity: _slideCtrl,
                child: SlideTransition(
                  position: Tween<Offset>(
                      begin: const Offset(0, 0.06), end: Offset.zero)
                      .animate(CurvedAnimation(
                          parent: _slideCtrl, curve: Curves.easeOutCubic)),
                  child: Column(children: [
                    const SizedBox(height: 14),
                    _buildQuestionCard(countryIdx, loc),
                    const SizedBox(height: 16),
                    Expanded(child: _buildOptions(opts, correctOpt, loc)),
                    const SizedBox(height: 12),
                    _buildOpponentStatus(loc),
                    const SizedBox(height: 10),
                  ]),
                ),
              ),
            ),
          ]),
        )),
      ),
    );
  }

  Widget _buildTopBar(int currentQ, int total, loc) {
    final frac   = (_timeLeft / _timerSec).clamp(0.0, 1.0);
    final tColor = frac > 0.5 ? _kAccent
        : frac > 0.25 ? _kYellow : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: _kBgBar,
        border: Border(bottom: BorderSide(color: _kBorder))),
      child: Column(children: [
        Row(children: [
          _scoreChip(_myName, _myScore, _myStreak, _modeAccent, true, loc),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _kBgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kBorder)),
            child: Column(children: [
              Text('${currentQ + 1}/$total',
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(_isFlags ? '🚩' : '🏛️',
                  style: const TextStyle(fontSize: 14)),
            ])),
          const Spacer(),
          _scoreChip(_opName, _opScore, 0, Colors.white38, false, loc),
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (ctx, box) => Stack(children: [
          Container(height: 6,
              decoration: BoxDecoration(
                  color: _kBorder,
                  borderRadius: BorderRadius.circular(3))),
          AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            height: 6, width: box.maxWidth * frac,
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [tColor, tColor.withAlpha(150)]),
                borderRadius: BorderRadius.circular(3),
                boxShadow: [BoxShadow(
                    color: tColor.withAlpha(80), blurRadius: 5)]),
          ),
        ])),
        const SizedBox(height: 2),
        Align(
          alignment: Alignment.centerRight,
          child: Text('${_timeLeft.ceil()}s',
              style: TextStyle(color: tColor.withAlpha(180),
                  fontSize: 10, fontWeight: FontWeight.bold))),
      ]),
    );
  }

  Widget _scoreChip(String name, int score, int streak, Color color,
      bool isMe, loc) {
    final bonus = DuelService.streakBonusPublic(streak);
    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(isMe ? loc.duelYou : name,
            style: TextStyle(color: color,
                fontSize: 11, fontWeight: FontWeight.bold)),
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (!isMe && streak >= 5) ...[
            Text('🔥×$bonus', style: const TextStyle(fontSize: 10)),
            const SizedBox(width: 3),
          ],
          Text('$score ${loc.duelPts}',
              style: TextStyle(color: color,
                  fontSize: 20, fontWeight: FontWeight.bold)),
          if (isMe && streak >= 5) ...[
            const SizedBox(width: 3),
            Text('🔥×$bonus', style: const TextStyle(fontSize: 10)),
          ],
        ]),
      ],
    );
  }

  Widget _buildQuestionCard(int countryIdx, loc) {
    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (_, child) {
        final dx = sin(_shakeAnim.value * pi * 6) * 8 * (1 - _shakeAnim.value);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [_kAccent.withAlpha(20), _kBgCard]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _kBorder, width: 1.5),
            boxShadow: [BoxShadow(
                color: _kAccent.withAlpha(25), blurRadius: 20,
                offset: const Offset(0, 6))]),
          child: Column(children: [
            Text(_isFlags
                ? loc.triviaFlagQuestion
                : loc.triviaCapitalQuestion,
                style: TextStyle(
                    color: Colors.white.withAlpha(120), fontSize: 12),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (_isFlags)
              Text(WorldData.flag(countryIdx),
                  style: const TextStyle(fontSize: 80))
            else
              Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _kAccent.withAlpha(22),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _kBorder)),
                  child: Text('CAPITAL',
                      style: TextStyle(color: _kAccent, fontSize: 10,
                          fontWeight: FontWeight.bold, letterSpacing: 2))),
                const SizedBox(height: 10),
                Text(WorldData.capital(countryIdx),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 30, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
              ]),
          ]),
        ),
      ),
    );
  }

  Widget _buildOptions(List<int> opts, int correctOpt, loc) {
    const letters = ['A', 'B', 'C', 'D'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(4, (i) {
          final label      = context.read<LanguageProvider>().loc
              .countryL(WorldData.country(opts[i]));
          final isMine     = _myAnswerIdx == i;
          final isOpponent = _opAnswerIdx == i;
          final isCorrect  = i == correctOpt;

          Color bg, border, text;
          List<Widget> trailWidgets = [];

          if (_bothAnswered) {
            if (isCorrect) {
              bg = Colors.green.withAlpha(38);
              border = Colors.greenAccent;
              text = Colors.greenAccent;
              trailWidgets.add(const Icon(Icons.check_circle_rounded,
                  color: Colors.greenAccent, size: 18));
            } else if (isMine || isOpponent) {
              bg = Colors.red.withAlpha(35);
              border = Colors.redAccent;
              text = Colors.redAccent;
              trailWidgets.add(const Icon(Icons.cancel_rounded,
                  color: Colors.redAccent, size: 18));
            } else {
              bg = Colors.white.withAlpha(5);
              border = Colors.white.withAlpha(12);
              text = Colors.white24;
            }
            if (isMine) {
              trailWidgets.add(Container(
                margin: const EdgeInsets.only(left: 4),
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (isCorrect ? Colors.green : Colors.red)
                      .withAlpha(50),
                  borderRadius: BorderRadius.circular(8)),
                child: Text(loc.duelYou,
                    style: const TextStyle(color: Colors.white,
                        fontSize: 9, fontWeight: FontWeight.bold))));
            }
            if (isOpponent) {
              trailWidgets.add(Container(
                margin: const EdgeInsets.only(left: 4),
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(20),
                  borderRadius: BorderRadius.circular(8)),
                child: Text(_opName,
                    style: const TextStyle(color: Colors.white70,
                        fontSize: 9, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis)));
            }
          } else if (_myAnswered && isMine) {
            bg = _kAccent.withAlpha(28);
            border = _kAccent.withAlpha(160);
            text = _kAccent;
          } else if (_myAnswered) {
            bg = Colors.white.withAlpha(5);
            border = Colors.white.withAlpha(12);
            text = Colors.white30;
          } else {
            bg = _kBgCard;
            border = _kBorder;
            text = Colors.white;
          }

          return GestureDetector(
            onTap: () => _onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: border, width: 1.5),
                boxShadow: _bothAnswered && isCorrect
                    ? [BoxShadow(
                        color: Colors.greenAccent.withAlpha(30),
                        blurRadius: 10)]
                    : null),
              child: Row(children: [
                Container(
                  width: 26, height: 26,
                  decoration: BoxDecoration(
                    color: (_myAnswered ? border : _kAccent).withAlpha(28),
                    borderRadius: BorderRadius.circular(7)),
                  child: Center(child: Text(letters[i],
                      style: TextStyle(
                          color: _myAnswered ? border : _kAccent,
                          fontWeight: FontWeight.bold, fontSize: 11)))),
                const SizedBox(width: 10),
                Expanded(child: Text(label,
                    style: TextStyle(color: text,
                        fontWeight: FontWeight.w600, fontSize: 14))),
                ...trailWidgets,
              ]),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildOpponentStatus(loc) {
    if (_bothAnswered) return const SizedBox.shrink();
    return AnimatedOpacity(
      opacity: _myAnswered ? 1.0 : 0.6,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _kBgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (_opAnswered) ...[
            const Icon(Icons.check_circle_outline_rounded,
                color: Colors.greenAccent, size: 16),
            const SizedBox(width: 6),
            Text('$_opName ${loc.duelAlreadyAnswered}',
                style: const TextStyle(
                    color: Colors.greenAccent, fontSize: 12)),
          ] else ...[
            _WaitingDots(color: Colors.white38),
            const SizedBox(width: 8),
            Text('${loc.duelWaitingFor} $_opName...',
                style: const TextStyle(
                    color: Colors.white38, fontSize: 12)),
          ],
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _WaitingDots extends StatefulWidget {
  final Color color;
  const _WaitingDots({required this.color});
  @override
  State<_WaitingDots> createState() => _WaitingDotsState();
}

class _WaitingDotsState extends State<_WaitingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900))..repeat();
  }
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) {
      final step = (_c.value * 4).floor() % 4;
      return Row(mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => Container(
            width: 5, height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withAlpha(i <= step ? 220 : 60)))));
    });
}

// ─────────────────────────────────────────────────────────────────────────────
//  DuelResultScreen
// ─────────────────────────────────────────────────────────────────────────────
class DuelResultScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isChallenger;
  const DuelResultScreen({
    super.key, required this.data, required this.isChallenger});
  @override
  State<DuelResultScreen> createState() => _DuelResultScreenState();
}

class _DuelResultScreenState extends State<DuelResultScreen>
    with TickerProviderStateMixin {

  late AnimationController _podiumCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _podiumCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1200));
    _titleCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800));
    _confettiCtrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 3))..repeat();

    Future.delayed(const Duration(milliseconds: 300), () {
      _podiumCtrl.forward();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _titleCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _podiumCtrl.dispose();
    _titleCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc    = context.watch<LanguageProvider>().loc;
    final cScore = (widget.data['challengerScore'] as int?) ?? 0;
    final dScore = (widget.data['challengedScore'] as int?) ?? 0;
    final cName  = (widget.data['challengerName'] as String?) ?? 'Jugador 1';
    final dName  = (widget.data['challengedName'] as String?) ?? 'Jugador 2';

    final myScore = widget.isChallenger ? cScore : dScore;
    final opScore = widget.isChallenger ? dScore : cScore;
    final myName  = widget.isChallenger ? cName  : dName;
    final opName  = widget.isChallenger ? dName  : cName;

    final tie  = myScore == opScore;
    final iWon = myScore > opScore;

    final winnerName  = iWon ? myName  : (tie ? '' : opName);
    final winnerScore = iWon ? myScore : (tie ? myScore : opScore);
    final loserName   = iWon ? opName  : (tie ? '' : myName);
    final loserScore  = iWon ? opScore : (tie ? opScore : myScore);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _kBgDeep,
        body: GeoBackground(
          accent: tie ? _kYellow : iWon ? Colors.greenAccent : Colors.redAccent,
          child: SafeArea(
          child: Stack(children: [
            if (iWon || tie)
              AnimatedBuilder(
                animation: _confettiCtrl,
                builder: (_, __) => CustomPaint(
                    painter: _ConfettiPainter(_confettiCtrl.value),
                    child: const SizedBox.expand())),

            Column(children: [
              const SizedBox(height: 20),

              ScaleTransition(
                scale: CurvedAnimation(parent: _titleCtrl,
                    curve: Curves.elasticOut),
                child: Column(children: [
                  Container(
                    width: 40, height: 3,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: _kAccent,
                      borderRadius: BorderRadius.circular(2))),
                  Text(
                    tie ? loc.duelTie
                        : iWon ? loc.duelVictory : loc.duelDefeat,
                    style: TextStyle(
                        color: tie ? _kYellow
                            : iWon ? Colors.greenAccent : Colors.redAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(
                    tie ? loc.duelTieSub
                        : iWon ? loc.duelVictorySub : loc.duelDefeatSub,
                    style: TextStyle(
                        color: Colors.white.withAlpha(120), fontSize: 13)),
                ]),
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 220,
                child: tie
                    ? _buildTiePodium(myName, opName, myScore,
                        _podiumCtrl, loc)
                    : _buildPodium(winnerName, winnerScore,
                        loserName, loserScore, iWon, _podiumCtrl, loc),
              ),
              const SizedBox(height: 28),

              FadeTransition(
                opacity: _podiumCtrl,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _kBgCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _kBorder)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _resultStat(myName, myScore, loc.duelPts,
                          iWon || tie ? Colors.greenAccent : Colors.white54),
                      Container(width: 1, height: 50, color: _kBorder),
                      _resultStat(opName, opScore, loc.duelPts,
                          (!iWon && !tie) || tie
                              ? Colors.greenAccent : Colors.white54),
                    ]),
                ),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.popUntil(context, (r) => r.isFirst),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: _kBorder),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.home_rounded, size: 16),
                          const SizedBox(width: 6),
                          Text(loc.duelHome),
                        ]),
                    )),
                ]),
              ),
            ]),
          ]),
        )),
      ),
    );
  }

  Widget _buildPodium(String winner, int wScore, String loser, int lScore,
      bool iWon, AnimationController ctrl, loc) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = Curves.easeOutCubic.transform(ctrl.value);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _PodiumColumn(name: winner, score: wScore, height: 160 * t,
                color: _kYellow, emoji: '🥇',
                label: iWon ? '(${loc.duelYou})' : null,
                ptsLabel: loc.duelPts),
            const SizedBox(width: 16),
            _PodiumColumn(name: loser, score: lScore, height: 110 * t,
                color: const Color(0xFF4A7FA5), emoji: '🥈',
                label: !iWon ? '(${loc.duelYou})' : null,
                ptsLabel: loc.duelPts),
          ]);
      });
  }

  Widget _buildTiePodium(String n1, String n2, int score,
      AnimationController ctrl, loc) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = Curves.easeOutCubic.transform(ctrl.value);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _PodiumColumn(name: n1, score: score, height: 140 * t,
                color: _kYellow, emoji: '🤝',
                label: '(${loc.duelYou})', ptsLabel: loc.duelPts),
            const SizedBox(width: 16),
            _PodiumColumn(name: n2, score: score, height: 140 * t,
                color: _kYellow, emoji: '🤝', ptsLabel: loc.duelPts),
          ]);
      });
  }

  Widget _resultStat(String name, int score, String ptsLabel, Color color) =>
      Column(children: [
        Text(name, style: TextStyle(color: color,
            fontSize: 12, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text('$score', style: TextStyle(color: color,
            fontSize: 26, fontWeight: FontWeight.bold)),
        Text(ptsLabel,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ]);
}

// ─────────────────────────────────────────────────────────────────────────────
class _PodiumColumn extends StatelessWidget {
  final String  name;
  final int     score;
  final double  height;
  final Color   color;
  final String  emoji;
  final String? label;
  final String  ptsLabel;

  const _PodiumColumn({
    required this.name, required this.score, required this.height,
    required this.color, required this.emoji, required this.ptsLabel,
    this.label,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(emoji, style: const TextStyle(fontSize: 28)),
      const SizedBox(height: 4),
      Text(name, style: TextStyle(color: color, fontSize: 13,
          fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis),
      if (label != null)
        Text(label!, style: const TextStyle(
            color: Colors.white38, fontSize: 10)),
      const SizedBox(height: 6),
      Container(
        width: 100, height: height.clamp(0.0, 200.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [color.withAlpha(140), color.withAlpha(50)]),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          border: Border.all(color: color.withAlpha(100))),
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text('$score\n$ptsLabel',
              style: TextStyle(color: color,
                  fontSize: 16, fontWeight: FontWeight.bold, height: 1.2),
              textAlign: TextAlign.center)),
      ),
    ]);
}

// ─────────────────────────────────────────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter(this.t);

  static final _rng = Random(99);
  static final _pieces = List.generate(60, (_) => [
    _rng.nextDouble(), _rng.nextDouble(), _rng.nextDouble(),
    _rng.nextDouble(), _rng.nextDouble(),
  ]);

  static const _confettiColors = [
    Color(0xFF1A7FD4), Color(0xFFFFC107), Color(0xFF3DAA4A),
    Color(0xFFFF8F00), Color(0xFF00D4AA), Color(0xFFFF6B35),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pieces) {
      final x = p[0] * size.width + sin((t + p[4]) * pi * 2) * 30;
      final y = ((t * 0.4 + p[4]) % 1.0) * size.height * 1.2
          - size.height * 0.1;
      final s = (p[2] * 6 + 4).toDouble();
      final color = _confettiColors[
          (p[3] * _confettiColors.length).floor()
              .clamp(0, _confettiColors.length - 1)];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: s, height: s * 1.6),
            const Radius.circular(2)),
        Paint()..color = color.withAlpha(200),
      );
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}