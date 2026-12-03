import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/trivia_screen.dart';
import '../services/duel_service.dart';
import '../services/language_provider.dart';
import '../widgets/geo_ui.dart';
import 'duel_screen.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep  = Color(0xFF07101E);
const _kBgCard  = Color(0xFF0D1C2E);
const _kBorder  = Color(0xFF1A3A5C);
const _kAccent  = Color(0xFF1A7FD4);
const _kFlags   = Color(0xFFFF6B35);
const _kCapitals= Color(0xFF00D4AA);
// ─────────────────────────────────────────────────────────────────────────────

class DuelLobbyScreen extends StatefulWidget {
  final String     duelId;
  final String     friendName;
  final TriviaMode mode;
  final bool       isChallenger;

  const DuelLobbyScreen({
    super.key,
    required this.duelId,
    required this.friendName,
    required this.mode,
    required this.isChallenger,
  });

  @override
  State<DuelLobbyScreen> createState() => _DuelLobbyScreenState();
}

class _DuelLobbyScreenState extends State<DuelLobbyScreen>
    with TickerProviderStateMixin {

  final _svc = DuelService();
  StreamSubscription? _sub;
  bool _navigated = false;

  late AnimationController _pulseCtrl;
  late AnimationController _dotCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _dotCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();

    _sub = _svc.duelStream(widget.duelId).listen(_onDuelUpdate);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _pulseCtrl.dispose();
    _dotCtrl.dispose();
    super.dispose();
  }

  void _onDuelUpdate(DocumentSnapshot snap) {
    if (_navigated || !snap.exists) return;
    final data   = snap.data() as Map<String, dynamic>;
    final status = data['status'] as String? ?? 'pending';

    if (status == 'active') {
      _navigated = true;
      Navigator.pushReplacement(context, PageRouteBuilder(
        pageBuilder: (_, a, __) => DuelScreen(
          duelId:       widget.duelId,
          isChallenger: widget.isChallenger,
          mode:         widget.mode,
        ),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ));
    } else if (status == 'cancelled') {
      if (!mounted) return;
      final loc = context.read<LanguageProvider>().loc;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(loc.duelCancelled)));
    }
  }

  Future<void> _cancel() async {
    await _svc.declineDuel(widget.duelId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loc       = context.watch<LanguageProvider>().loc;
    final isFlags   = widget.mode == TriviaMode.flags;
    final modeEmoji = isFlags ? '🚩' : '🏛️';
    final modeName  = isFlags ? loc.menuFlags : loc.menuCapitals;
    final accent    = isFlags ? _kFlags : _kCapitals;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _cancel();
      },
      child: Scaffold(
        backgroundColor: _kBgDeep,
        body: GeoBackground(accent: accent, child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  // ── Header ────────────────────────────────────────────────
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      width: 3, height: 20,
                      decoration: BoxDecoration(
                        color: _kAccent,
                        borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Text(loc.duelTitle,
                        style: const TextStyle(
                            color: _kAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.5)),
                    const SizedBox(width: 8),
                    Container(
                      width: 3, height: 20,
                      decoration: BoxDecoration(
                        color: _kAccent,
                        borderRadius: BorderRadius.circular(2))),
                  ]),
                  const SizedBox(height: 32),

                  // ── Pulso animado ─────────────────────────────────────────
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, __) {
                      final s = 1.0 + _pulseCtrl.value * 0.12;
                      return Stack(alignment: Alignment.center, children: [
                        Transform.scale(scale: s,
                            child: Container(width: 130, height: 130,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent.withAlpha(18)))),
                        Transform.scale(scale: (s + 1) / 2,
                            child: Container(width: 105, height: 105,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _kAccent.withAlpha(25)))),
                        Container(
                          width: 82, height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [
                              _kAccent.withAlpha(80), _kBgCard]),
                            border: Border.all(
                                color: accent.withAlpha(120), width: 2)),
                          child: Center(child: Text(modeEmoji,
                              style: const TextStyle(fontSize: 38)))),
                      ]);
                    },
                  ),
                  const SizedBox(height: 32),

                  // ── Nombre del amigo ──────────────────────────────────────
                  Text(
                    widget.isChallenger
                        ? loc.duelSentTo
                        : loc.duelFrom,
                    style: TextStyle(
                        color: Colors.white.withAlpha(130), fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(widget.friendName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  // ── Badge de modo ─────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: accent.withAlpha(80))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(modeEmoji, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 6),
                      Text('${loc.duelMode} $modeName · 30 ${loc.duelQuestions}',
                          style: TextStyle(color: accent, fontSize: 13,
                              fontWeight: FontWeight.bold)),
                    ])),
                  const SizedBox(height: 28),

                  // ── Separador ─────────────────────────────────────────────
                  Row(children: [
                    Expanded(child: Divider(color: _kBorder)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle, color: _kAccent))),
                    Expanded(child: Divider(color: _kBorder)),
                  ]),
                  const SizedBox(height: 20),

                  // ── Puntos animados de espera ─────────────────────────────
                  AnimatedBuilder(
                    animation: _dotCtrl,
                    builder: (_, __) {
                      final dots = '.' * ((_dotCtrl.value * 4).floor() % 4);
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _kAccent.withAlpha(160))),
                          const SizedBox(width: 10),
                          Text(
                            widget.isChallenger
                                ? '${loc.duelWaiting}$dots'
                                : '${loc.duelPreparing}$dots',
                            style: TextStyle(
                                color: Colors.white.withAlpha(100),
                                fontSize: 14)),
                        ]);
                    },
                  ),
                  const SizedBox(height: 48),

                  // ── Botón cancelar ────────────────────────────────────────
                  OutlinedButton.icon(
                    onPressed: _cancel,
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white38, size: 18),
                    label: Text(
                      widget.isChallenger
                          ? loc.duelCancelChallenge
                          : loc.duelDecline,
                      style: const TextStyle(color: Colors.white38)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: _kBorder),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  ),
                ],
              ),
            ),
          ),
        )),
      ),
    );
  }
}