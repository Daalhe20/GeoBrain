import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/regions_data.dart';
import '../data/worldle_data.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  WorldleScreen — adivina el país en ≤ 8 intentos con 7 categorías de pistas
//  Paleta: GeoMemory (azul marino + azules)
// ─────────────────────────────────────────────────────────────────────────────

class WorldleScreen extends StatefulWidget {
  const WorldleScreen({super.key});
  @override
  State<WorldleScreen> createState() => _WorldleScreenState();
}

class _WorldleScreenState extends State<WorldleScreen>
    with TickerProviderStateMixin {

  static const _maxGuesses = 8;

  // ── Paleta GeoMemory ───────────────────────────────────────────────────────
  static const _accent  = Color(0xFF1A7FD4); // azul principal
  static const _accentL = Color(0xFF42A5F5); // azul claro
  static const _accentD = Color(0xFF0D5EA0); // azul oscuro
  static const _dark    = Color(0xFF07101E); // fondo profundo
  static const _card    = Color(0xFF0D1C2E); // card / header
  static const _cell    = Color(0xFF0A1628); // fondo de celda
  static const _border  = Color(0xFF1A3A5C); // borde sutil
  // ──────────────────────────────────────────────────────────────────────────

  // Estado del juego
  late WCountry        _target;
  final List<WCountry> _guesses = [];
  bool  _won      = false;
  bool  _lost     = false;
  int   _gamesWon = 0;
  int   _streak   = 0;
  int   _record   = 0;

  // Firebase
  String? _uid;

  // Input
  final _inputCtrl  = TextEditingController();
  final _inputFocus = FocusNode();
  List<WCountry> _suggestions = [];

  // Animaciones
  late AnimationController _shakeCtrl;
  late Animation<double>   _shakeAnim;
  late AnimationController _winCtrl;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));

    _winCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 12))
      ..repeat(reverse: true);

    _newGame();
    _uid = FirebaseAuth.instance.currentUser?.uid;
    _loadRecord();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _inputFocus.dispose();
    _shakeCtrl.dispose();
    _winCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  // ── Firebase ───────────────────────────────────────────────────────────────
  Future<void> _loadRecord() async {
    if (_uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(_uid).get();
    final data = doc.data() ?? {};
    if (mounted) {
      setState(() => _record = (data['worldleRecord'] as int?) ?? 0);
    }
  }

  Future<void> _saveRecord(int r) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance
        .collection('users').doc(_uid)
        .set({'worldleRecord': r}, SetOptions(merge: true));
  }

  // ── Lógica del juego ───────────────────────────────────────────────────────
  void _newGame() {
    final rng = Random();
    _target = WorldleData.countries[rng.nextInt(WorldleData.length)];
    setState(() {
      _guesses.clear();
      _won  = false;
      _lost = false;
      _inputCtrl.clear();
      _suggestions = [];
    });
    _inputFocus.requestFocus();
  }

  void _onInput(String val) {
    final q = val.trim();
    if (q.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    // Se puede buscar en español o en el idioma de la app
    final qn = normalizeName(q);
    String tr(WCountry c) => _l.countryL(c.name);
    setState(() {
      _suggestions = WorldleData.countries
          .where((c) => normalizeName(tr(c)).startsWith(qn) ||
              normalizeName(c.name).startsWith(qn))
          .toList()
        ..sort((a, b) => normalizeName(tr(a)).compareTo(normalizeName(tr(b))));
    });
  }

  void _submit(WCountry country) {
    if (_won || _lost) return;
    if (_guesses.any((g) => g.name == country.name)) {
      _shakeCtrl.forward(from: 0);
      _snack(_l.alreadyTried(_l.countryL(country.name)));
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _guesses.add(country);
      _inputCtrl.clear();
      _suggestions = [];
    });

    if (country.name == _target.name) {
      HapticFeedback.heavyImpact();
      _winCtrl.forward(from: 0);
      final newStreak = _streak + 1;
      final newRecord = newStreak > _record ? newStreak : _record;
      setState(() {
        _won = true;
        _gamesWon++;
        _streak   = newStreak;
        _record   = newRecord;
      });
      if (newStreak > _record - 1) _saveRecord(newRecord);
    } else if (_guesses.length >= _maxGuesses) {
      if (_streak > _record) {
        _record = _streak;
        _saveRecord(_record);
      }
      setState(() {
        _lost   = true;
        _streak = 0;
      });
    }
    _inputFocus.requestFocus();
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.info_outline_rounded,
              color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        backgroundColor: _card,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16)));

  // ── Comparaciones ──────────────────────────────────────────────────────────
  _CellState _cmpContinent(WCountry g) =>
      g.continent == _target.continent ? _CellState.correct : _CellState.wrong;

  _CellState _cmpColors(WCountry g) {
    final tc = _target.colors.toSet();
    final gc = g.colors.toSet();
    final common = tc.intersection(gc).length;
    if (common == tc.length && gc.length == tc.length) return _CellState.correct;
    if (common > 0) return _CellState.partial;
    return _CellState.wrong;
  }

  _CellState _cmpCoast(WCountry g) =>
      g.hasCoast == _target.hasCoast ? _CellState.correct : _CellState.wrong;

  _CellState _cmpLatitude(WCountry g) =>
      g.latitude == _target.latitude ? _CellState.correct : _CellState.wrong;

  _CellState _cmpCurrency(WCountry g) =>
      g.currency == _target.currency ? _CellState.correct : _CellState.wrong;

  _CellState _cmpLanguage(WCountry g) =>
      g.language == _target.language ? _CellState.correct : _CellState.wrong;

  _PopResult _cmpPopulation(WCountry g) {
    const eps = 5.0;
    final diff = g.population - _target.population;
    if (diff.abs() <= eps) return _PopResult.equal;
    return diff > 0 ? _PopResult.higher : _PopResult.lower;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════
  @override
  /// Textos en el idioma elegido (build se suscribe con watch).
  AppLocalizations get _l => context.read<LanguageProvider>().loc;

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: _dark,
      body: Stack(children: [
        // Fondo animado igual al LoginScreen
        AnimatedBuilder(
          animation: _bgCtrl,
          builder: (_, __) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _WldBgPainter(_bgCtrl.value))),
        SafeArea(
          child: Column(children: [
            _buildHeader(),
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Column(children: [
                _buildLegend(),
                const SizedBox(height: 8),
                _buildGrid(),
                ..._buildEmptySlots(),
                const SizedBox(height: 16),
                if (!_won && !_lost) _buildInput(),
                if (_won)  _buildWin(),
                if (_lost) _buildLose(),
                const SizedBox(height: 24),
              ]),
            )),
          ]),
        ),
      ]),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: _card.withAlpha(220),
        border: Border(bottom: BorderSide(color: _border)),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(80), blurRadius: 12)]),
      child: Row(children: [
        _iconBtn(Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.pop(context)),
        const SizedBox(width: 10),
        // Logo con gradiente GeoMemory
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [_accentL, _accent, _accentD],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(
                color: _accent.withAlpha(80), blurRadius: 8)]),
          child: const Center(
              child: Text('🌍', style: TextStyle(fontSize: 20)))),
        const SizedBox(width: 10),
        // Título con gradiente GeoMemory
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
                colors: [_accentL, Colors.white, _accentL],
                stops: [0.0, 0.5, 1.0]).createShader(r),
            child: const Text('WORLDLE',
                style: TextStyle(color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18, letterSpacing: 2.5))),
          Text(_l.attemptsOf(_guesses.length, _maxGuesses),
              style: const TextStyle(color: Colors.white38, fontSize: 10,
                  letterSpacing: 0.5)),
        ]),
        const Spacer(),
        _statChip('🏆', '$_record'),
        const SizedBox(width: 6),
        _statChip('🔥', '$_streak'),
        const SizedBox(width: 8),
        // Botón nuevo juego con estilo GeoMemory
        GestureDetector(
          onTap: _newGame,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: _accent.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _accent.withAlpha(100))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.refresh_rounded, color: _accentL, size: 15),
              const SizedBox(width: 4),
              Text('Nuevo', style: TextStyle(
                  color: _accentL,
                  fontSize: 12, fontWeight: FontWeight.bold)),
            ]))),
      ]),
    );
  }

  Widget _iconBtn(IconData icon, {required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border)),
          child: Icon(icon, color: Colors.white54, size: 14)));

  Widget _statChip(String emoji, String val) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(6),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: _border)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(emoji, style: const TextStyle(fontSize: 12)),
      const SizedBox(width: 4),
      Text(val, style: const TextStyle(
          color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
    ]));

  // ── Leyenda de columnas ────────────────────────────────────────────────────
  List<(String, String)> get _cols => [
    ('🌍', _l.colContinent),
    ('🎨', _l.colFlag),
    ('👥', _l.colPopulation),
    ('🌊', _l.colCoast),
    ('🧭', _l.colPosition),
    ('💰', _l.colCurrency),
    ('🗣️', _l.colLanguage),
  ];

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: BoxDecoration(
        color: _card.withAlpha(160),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border)),
      child: Row(children: [
        SizedBox(
          width: 88,
          child: Center(child: Text(_l.countryCol,
              style: const TextStyle(color: Colors.white30, fontSize: 9,
                  fontWeight: FontWeight.bold, letterSpacing: 1.2)))),
        ..._cols.map((c) => Expanded(child: Column(children: [
          Text(c.$1, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 2),
          Text(c.$2,
              style: const TextStyle(color: Colors.white30, fontSize: 7.5,
                  fontWeight: FontWeight.w700, letterSpacing: 0.3),
              textAlign: TextAlign.center),
        ]))),
      ]),
    );
  }

  // ── Grid ───────────────────────────────────────────────────────────────────
  Widget _buildGrid() {
    if (_guesses.isEmpty) return const SizedBox.shrink();
    return Column(
      children: List.generate(_guesses.length, (i) {
        final g      = _guesses[i];
        final isLast = i == _guesses.length - 1;
        return TweenAnimationBuilder<double>(
          key: ValueKey(i),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 300 + i * 40),
          curve: Curves.easeOutBack,
          builder: (_, v, child) => Transform.scale(
              scaleY: v, alignment: Alignment.topCenter, child: child),
          child: _GuessRow(
            guess:      g,
            target:     _target,
            isLast:     isLast,
            correct:    g.name == _target.name,
            continent:  _cmpContinent(g),
            colors:     _cmpColors(g),
            population: _cmpPopulation(g),
            coast:      _cmpCoast(g),
            latitude:   _cmpLatitude(g),
            currency:   _cmpCurrency(g),
            language:   _cmpLanguage(g),
          ));
      }));
  }

  List<Widget> _buildEmptySlots() {
    final remaining = _maxGuesses - _guesses.length;
    if (remaining <= 0 || _won || _lost) return [];
    return List.generate(remaining, (i) => Container(
      margin: const EdgeInsets.only(top: 6),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: i == 0 ? _accent.withAlpha(50) : _border.withAlpha(80))),
      child: Row(children: [
        const SizedBox(width: 6),
        Container(
          width: 80, height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(4),
            borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text(
              i == 0 ? _l.typeCountry : '',
              style: const TextStyle(color: Colors.white24, fontSize: 10)))),
        ...List.generate(7, (_) => Expanded(child: Center(
          child: Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(4),
              borderRadius: BorderRadius.circular(8)))))),
      ])));
  }

  // ── Input ──────────────────────────────────────────────────────────────────
  Widget _buildInput() {
    final remaining = _maxGuesses - _guesses.length;
    return Column(children: [
      // Campo de texto con shake y estilo GeoMemory
      AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(
              sin(_shakeAnim.value * pi * 6) * 8 * (1 - _shakeAnim.value), 0),
          child: child),
        child: Container(
          decoration: BoxDecoration(
            color: _cell,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _accent.withAlpha(130), width: 1.5),
            boxShadow: [BoxShadow(
                color: _accent.withAlpha(25), blurRadius: 16, spreadRadius: 1)]),
          child: Row(children: [
            const Padding(padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('🔍', style: TextStyle(fontSize: 18))),
            Expanded(child: TextField(
              controller: _inputCtrl,
              focusNode:  _inputFocus,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              cursorColor: _accentL,
              decoration: InputDecoration(
                hintText: _l.typeCountry,
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16)),
              onChanged: _onInput,
              textCapitalization: TextCapitalization.words,
            )),
            if (_inputCtrl.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white38, size: 18),
                  onPressed: () {
                    _inputCtrl.clear();
                    setState(() => _suggestions = []);
                  })),
          ])),
      ),

      // Lista de sugerencias
      if (_suggestions.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(top: 4),
          constraints: const BoxConstraints(maxHeight: 210),
          decoration: BoxDecoration(
            color: _cell,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
            boxShadow: [const BoxShadow(
                color: Color(0x55000000), blurRadius: 20)]),
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: _suggestions.length,
            separatorBuilder: (_, __) =>
                Divider(height: 1, color: _border, indent: 14, endIndent: 14),
            itemBuilder: (_, i) {
              final c    = _suggestions[i];
              final used = _guesses.any((g) => g.name == c.name);
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: used ? null : () => _submit(c),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(children: [
                      Text(c.flag, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_l.countryL(c.name), style: TextStyle(
                              color: used ? Colors.white24 : Colors.white,
                              fontSize: 13, fontWeight: FontWeight.w700)),
                          Text('${_l.continentName(c.continentLabel)} · '
                              '${c.currency}',
                              style: TextStyle(
                                  color: used
                                      ? Colors.white12 : Colors.white38,
                                  fontSize: 10)),
                        ])),
                      if (used)
                        const Icon(Icons.check_rounded,
                            color: Colors.white24, size: 15)
                      else
                        Icon(Icons.east_rounded,
                            color: _accentL.withAlpha(80), size: 14),
                    ]))));
            })),

      // Indicador de intentos restantes
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _l.attemptsLeftText(remaining),
              style: const TextStyle(
                  color: Colors.white38, fontSize: 11, letterSpacing: 0.3)),
            const SizedBox(width: 14),
            ...List.generate(_maxGuesses, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 10, height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: i < _guesses.length
                    ? const LinearGradient(
                        colors: [_accentL, _accent])
                    : null,
                color: i < _guesses.length
                    ? null : Colors.white.withAlpha(18),
                boxShadow: i < _guesses.length
                    ? [BoxShadow(
                        color: _accent.withAlpha(100), blurRadius: 5)]
                    : null))),
          ])),
    ]);
  }

  // ── Victoria ───────────────────────────────────────────────────────────────
  Widget _buildWin() => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 700),
    curve: Curves.elasticOut,
    builder: (_, v, child) => Transform.scale(scale: v, child: child),
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1B4D1E), Color(0xFF0A2B0C)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: Colors.greenAccent.withAlpha(90), width: 1.5),
        boxShadow: [BoxShadow(
            color: Colors.green.withAlpha(40),
            blurRadius: 24, spreadRadius: 2)]),
      child: Column(children: [
        const Text('🎉', style: TextStyle(fontSize: 50)),
        const SizedBox(height: 8),
        ShaderMask(
          shaderCallback: (r) => const LinearGradient(
              colors: [Colors.greenAccent, Color(0xFF80E27E)]).createShader(r),
          child: Text(_l.worldleCorrect, style: const TextStyle(
              color: Colors.white, fontSize: 22,
              fontWeight: FontWeight.w900, letterSpacing: 2.5))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(12),
            borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(_target.flag, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_l.countryL(_target.name), style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16, fontWeight: FontWeight.bold)),
              Text('${_l.continentName(_target.continentLabel)} · '
                  '${_target.currency}',
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 11)),
            ]),
          ])),
        const SizedBox(height: 8),
        Text(
          _l.solvedInText(_guesses.length, _streak),
          style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 18),
        _playAgainBtn(),
      ])));

  // ── Derrota ────────────────────────────────────────────────────────────────
  Widget _buildLose() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
          colors: [Color(0xFF3E0000), Color(0xFF1A0000)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
          color: Colors.redAccent.withAlpha(90), width: 1.5),
      boxShadow: [BoxShadow(
          color: Colors.red.withAlpha(35), blurRadius: 20, spreadRadius: 2)]),
    child: Column(children: [
      const Text('😔', style: TextStyle(fontSize: 50)),
      const SizedBox(height: 8),
      Text(_l.worldleGameOver, style: const TextStyle(
          color: Colors.redAccent, fontSize: 22,
          fontWeight: FontWeight.w900, letterSpacing: 2.5)),
      const SizedBox(height: 4),
      Text(_l.worldleItWas,
          style: const TextStyle(color: Colors.white38, fontSize: 12)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(_target.flag, style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_l.countryL(_target.name), style: const TextStyle(
                color: Colors.white,
                fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(_l.continentName(_target.continentLabel),
                style: const TextStyle(
                    color: Colors.white54, fontSize: 11)),
            Text('${_target.currency} · ${_target.language}',
                style: const TextStyle(
                    color: Colors.white38, fontSize: 11)),
          ]),
        ])),
      const SizedBox(height: 18),
      _playAgainBtn(),
    ]));

  // ── Botón "Jugar de nuevo" con gradiente GeoMemory ─────────────────────────
  Widget _playAgainBtn() => SizedBox(
    width: double.infinity, height: 50,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [_accentL, _accent, _accentD],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: _accent.withAlpha(90),
            blurRadius: 16, offset: const Offset(0, 4))]),
      child: ElevatedButton.icon(
        onPressed: _newGame,
        icon: const Icon(Icons.replay_rounded,
            color: Colors.white, size: 18),
        label: Text(_l.playAgain, style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14))))));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Fila de un intento
// ─────────────────────────────────────────────────────────────────────────────
enum _CellState { correct, partial, wrong }
enum _PopResult  { equal, higher, lower }

class _GuessRow extends StatelessWidget {
  final WCountry   guess, target;
  final bool       isLast, correct;
  final _CellState continent, colors, coast, latitude, currency, language;
  final _PopResult population;

  const _GuessRow({
    required this.guess,      required this.target,
    required this.isLast,     required this.correct,
    required this.continent,  required this.colors,
    required this.population, required this.coast,
    required this.latitude,   required this.currency,
    required this.language,
  });

  // Accent para el borde correcto (igual que el LoginScreen)
  static const _accent  = Color(0xFF1A7FD4);
  static const _accentL = Color(0xFF42A5F5);

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        gradient: correct
            ? LinearGradient(colors: [
                Colors.greenAccent.withAlpha(18),
                Colors.green.withAlpha(10)])
            : null,
        color: correct ? null : Colors.white.withAlpha(5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: correct
              ? Colors.greenAccent.withAlpha(90)
              : isLast && !correct
                  ? Colors.redAccent.withAlpha(60)
                  : const Color(0xFF1A3A5C),
          width: correct ? 1.5 : 1)),
      child: Row(children: [
        // Nombre + bandera
        SizedBox(width: 86, child: Row(children: [
          Text(guess.flag, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 5),
          Expanded(child: Text(loc.countryL(guess.name),
              style: TextStyle(
                  color: correct ? Colors.greenAccent : Colors.white,
                  fontSize: 10.5, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis, maxLines: 2)),
        ])),
        // 7 columnas de pistas
        Expanded(child: _Cell(
            state: continent,
            label: loc.continentName(guess.continentLabel), icon: '🌍')),
        Expanded(child: _ColorCell(
            state: colors, colors: guess.colors)),
        Expanded(child: _PopCell(
            result: population, value: guess.population)),
        Expanded(child: _Cell(
            state: coast,
            label: guess.hasCoast ? loc.yesWord : loc.noWord,
            icon: guess.hasCoast ? '🌊' : '🏜️')),
        Expanded(child: _Cell(
            state: latitude,
            label: switch (guess.latitude) {
              WLatitude.norte  => loc.latNorth,
              WLatitude.centro => loc.latCenter,
              WLatitude.sur    => loc.latSouth,
            },
            icon: guess.latitude == WLatitude.norte ? '⬆️'
                : guess.latitude == WLatitude.sur   ? '⬇️' : '➡️')),
        Expanded(child: _TextCell(
            state: currency,  label: guess.currency,  icon: '💰')),
        Expanded(child: _TextCell(
            state: language,  label: guess.language,  icon: '🗣️')),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers de color de celda — igual que el original, sin cambios
// ─────────────────────────────────────────────────────────────────────────────
Color _cellBg(_CellState s) => switch (s) {
  _CellState.correct => const Color(0xFF1B4D1E),
  _CellState.partial => const Color(0xFF4A3800),
  _CellState.wrong   => const Color(0xFF0A1220),
};

Color _cellBorder(_CellState s) => switch (s) {
  _CellState.correct => Colors.greenAccent.withAlpha(140),
  _CellState.partial => Colors.amber.withAlpha(140),
  _CellState.wrong   => const Color(0xFF1A3A5C),
};

Color _cellText(_CellState s) => switch (s) {
  _CellState.correct => Colors.greenAccent,
  _CellState.partial => Colors.amber,
  _CellState.wrong   => Colors.white54,
};

// ─────────────────────────────────────────────────────────────────────────────
//  Celda genérica (continente, costa, latitud)
// ─────────────────────────────────────────────────────────────────────────────
class _Cell extends StatelessWidget {
  final _CellState state;
  final String label, icon;
  const _Cell({
      required this.state, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 2),
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 1),
    decoration: BoxDecoration(
      color: _cellBg(state),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _cellBorder(state))),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(icon, style: const TextStyle(fontSize: 13)),
      const SizedBox(height: 2),
      Text(label,
          style: TextStyle(color: _cellText(state),
              fontSize: 8.5, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center, maxLines: 2,
          overflow: TextOverflow.ellipsis),
    ]));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Celda de texto largo (moneda, idioma)
// ─────────────────────────────────────────────────────────────────────────────
class _TextCell extends StatelessWidget {
  final _CellState state;
  final String label, icon;
  const _TextCell({
      required this.state, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 2),
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
    decoration: BoxDecoration(
      color: _cellBg(state),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _cellBorder(state))),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(icon, style: const TextStyle(fontSize: 13)),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label,
            style: TextStyle(color: _cellText(state),
                fontSize: 8.5, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center, maxLines: 2)),
    ]));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Celda de colores de bandera
// ─────────────────────────────────────────────────────────────────────────────
class _ColorCell extends StatelessWidget {
  final _CellState   state;
  final List<String> colors;
  const _ColorCell({required this.state, required this.colors});

  static const _colorMap = {
    'Rojo':     Color(0xFFEF5350),
    'Azul':     Color(0xFF42A5F5),
    'Verde':    Color(0xFF66BB6A),
    'Amarillo': Color(0xFFFFCA28),
    'Blanco':   Color(0xFFFFFFFF),
    'Negro':    Color(0xFF424242),
    'Naranja':  Color(0xFFFF7043),
    'Granate':  Color(0xFF880E4F),
  };

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 2),
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
    decoration: BoxDecoration(
      color: _cellBg(state),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _cellBorder(state))),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🎨', style: TextStyle(fontSize: 12)),
      const SizedBox(height: 3),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 2, runSpacing: 2,
        children: colors.take(4).map((c) => Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            color: _colorMap[c] ?? Colors.white38,
            shape: BoxShape.circle,
            border: Border.all(
                color: Colors.black.withAlpha(60), width: 0.5)),
        )).toList()),
    ]));
}

// ─────────────────────────────────────────────────────────────────────────────
//  Celda de población con flecha
// ─────────────────────────────────────────────────────────────────────────────
class _PopCell extends StatelessWidget {
  final _PopResult result;
  final double     value;
  const _PopCell({required this.result, required this.value});

  String get _label {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}B';
    if (value >= 1)    return '${value.toStringAsFixed(0)}M';
    return '${(value * 1000).toStringAsFixed(0)}K';
  }

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color textColor, String arrow) =
      switch (result) {
        _PopResult.equal  => (
            const Color(0xFF1B4D1E),
            Colors.greenAccent.withAlpha(140),
            Colors.greenAccent,
            '✅'),
        _PopResult.higher => (
            const Color(0xFF0A1220),
            const Color(0xFF1A3A5C),
            Colors.redAccent,
            '🔻'),
        _PopResult.lower  => (
            const Color(0xFF0A1220),
            const Color(0xFF1A3A5C),
            Colors.lightGreenAccent,
            '🔺'),
      };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(arrow, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 1),
        Text(_label, style: TextStyle(
            color: textColor, fontSize: 8.5, fontWeight: FontWeight.bold)),
        Text(context.watch<LanguageProvider>().loc.inhabShort,
            style: TextStyle(
            color: textColor.withAlpha(110), fontSize: 7.5)),
      ]));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Fondo animado — idéntico al del LoginScreen (paleta GeoMemory)
// ─────────────────────────────────────────────────────────────────────────────
class _WldBgPainter extends CustomPainter {
  final double t;
  _WldBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Gradiente base — azul marino profundo
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [
          Color(0xFF04090F), Color(0xFF071020),
          Color(0xFF0A1628), Color(0xFF050C16),
        ],
        stops: [0.0, 0.3, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h)));

    _paintGrid(canvas, w, h);
    _paintNebulas(canvas, w, h);
    _paintStars(canvas, w, h);
    _paintAurora(canvas, w, h);
  }

  void _paintGrid(Canvas canvas, double w, double h) {
    final p = Paint()
      ..color = Colors.white.withAlpha(6)
      ..strokeWidth = 0.5;
    const step = 52.0;
    for (double x = 0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), p);
    }
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), p);
    }
    final pc = Paint()
      ..color = Colors.white.withAlpha(9)
      ..strokeWidth = 0.7;
    for (double x = step; x < w; x += step * 3) {
      for (double y = step; y < h; y += step * 3) {
        canvas.drawLine(Offset(x - 4, y), Offset(x + 4, y), pc);
        canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), pc);
      }
    }
  }

  void _paintNebulas(Canvas canvas, double w, double h) {
    const nebulas = [
      (0.15, 0.12, 200.0, Color(0xFF1A7FD4), 22),
      (0.85, 0.10, 180.0, Color(0xFF0D5EA0), 28),
      (0.50, 0.48, 250.0, Color(0xFF071525), 85),
      (0.05, 0.80, 160.0, Color(0xFF0A2040), 55),
      (0.90, 0.72, 140.0, Color(0xFF3DAA4A), 30),
      (0.60, 0.20, 120.0, Color(0xFF1A7FD4), 14),
    ];
    for (final (rx, ry, r, color, alpha) in nebulas) {
      final dx = sin(t * pi * 2 + rx * 5) * 20;
      final dy = cos(t * pi * 2 + ry * 5) * 14;
      final cx = w * rx + dx, cy = h * ry + dy;
      canvas.drawCircle(Offset(cx, cy), r, Paint()
        ..shader = RadialGradient(
            colors: [color.withAlpha(alpha), Colors.transparent])
            .createShader(Rect.fromCircle(
                center: Offset(cx, cy), radius: r)));
    }
  }

  void _paintStars(Canvas canvas, double w, double h) {
    final rng = Random(99);
    for (int i = 0; i < 140; i++) {
      final x     = rng.nextDouble() * w;
      final y     = rng.nextDouble() * h;
      final r     = 0.4 + rng.nextDouble() * 1.8;
      final speed = 0.8 + rng.nextDouble() * 1.4;
      final blink = (sin((t * speed * pi * 2) + i * 0.9)
              * 0.4 + 0.6)
          .clamp(0.0, 1.0);
      final tinted = i % 6 == 0;
      final color  = tinted
          ? const Color(0xFF42A5F5).withAlpha((blink * 170).toInt())
          : Colors.white.withAlpha((blink * 190).toInt());
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
    }
  }

  void _paintAurora(Canvas canvas, double w, double h) {
    final pulse =
        (sin(t * pi * 2) * 0.35 + 0.65).clamp(0.0, 1.0);

    for (int i = 0; i < 3; i++) {
      final offset = (i - 1) * 70.0;
      final cx = w * 0.5 + offset;
      canvas.drawCircle(Offset(cx, -20), 200, Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFF1A7FD4).withAlpha((22 * pulse).toInt()),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(
            center: Offset(cx, -20), radius: 200)));
    }

    canvas.drawCircle(Offset(w * 0.5, h + 20), 240, Paint()
      ..shader = RadialGradient(colors: [
        const Color(0xFF0D5EA0).withAlpha(20),
        Colors.transparent,
      ]).createShader(Rect.fromCircle(
          center: Offset(w * 0.5, h + 20), radius: 240)));

    final path = Path()
      ..moveTo(w * 0.35, 0)
      ..lineTo(w * 0.55, 0)
      ..lineTo(w * 0.75, h * 0.5)
      ..lineTo(w * 0.55, h * 0.5)
      ..close();
    canvas.drawPath(path, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF1A7FD4).withAlpha((10 * pulse).toInt()),
          Colors.transparent,
        ]).createShader(Rect.fromLTWH(0, 0, w, h * 0.5)));
  }

  @override
  bool shouldRepaint(_WldBgPainter o) => o.t != t;
}