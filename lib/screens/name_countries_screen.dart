import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/regions_data.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../services/quiz_factory.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

const _kAccent = Color(0xFF5C6BC0);

// ─────────────────────────────────────────────────────────────────────────────
//  Selector de región
// ─────────────────────────────────────────────────────────────────────────────
class NameCountriesScreen extends StatefulWidget {
  const NameCountriesScreen({super.key});
  @override
  State<NameCountriesScreen> createState() => _NameCountriesScreenState();
}

class _NameCountriesScreenState extends State<NameCountriesScreen> {
  final _auth = AuthService();
  Map<String, dynamic> _data = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await _auth.getUserData();
    if (mounted) setState(() => _data = d);
  }

  Future<void> _open(NameRegion r) async {
    await Navigator.push(context, MaterialPageRoute(
        builder: (_) => _NameGame(region: r)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return Scaffold(
    backgroundColor: Geo.bgDeep,
    body: GeoBackground(
      accent: _kAccent,
      child: SafeArea(child: Column(children: [
        GeoHeader(
          title: loc.modeAtlas,
          subtitle: loc.modeAtlasSub,
          emoji: '🗺️', accent: const Color(0xFF9FA8DA)),
        Expanded(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              GeoCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Text('⌨️', style: TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    loc.languageCode == 'es'
                        ? loc.atlasHowTo
                        : '${loc.atlasHowTo}\n${loc.atlasNote}',
                    style: TextStyle(color: Colors.white.withAlpha(180),
                        fontSize: 12.5, height: 1.35))),
                ])),
              const SizedBox(height: 18),
              GeoSectionTitle(loc.chooseRegion,
                  color: const Color(0xFF9FA8DA)),
              for (int i = 0; i < kNameRegions.length; i++)
                GeoAppear(index: i, child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RegionCard(
                    region: kNameRegions[i],
                    record: (_data[RecordKeys.nameRegion(
                        kNameRegions[i].id)] as int?) ?? 0,
                    onTap: () => _open(kNameRegions[i])))),
            ]),
        ))),
      ])),
    ),
  );
  }
}

class _RegionCard extends StatelessWidget {
  final NameRegion region;
  final int record;
  final VoidCallback onTap;
  const _RegionCard(
      {required this.region, required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final total = region.countries.length;
    final mins  = (region.seconds / 60).round();
    final loc   = context.watch<LanguageProvider>().loc;
    return GeoCard(
      accent: region.color,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: region.color.withAlpha(35),
            border: Border.all(color: region.color.withAlpha(140))),
          child: Center(child: Text(region.emoji,
              style: const TextStyle(fontSize: 26)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.continentName(region.title),
                style: const TextStyle(color: Colors.white,
                fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(loc.regionInfo(total, mins), style: TextStyle(
                color: Colors.white.withAlpha(130), fontSize: 12)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: record / total, minHeight: 5,
                backgroundColor: Colors.white.withAlpha(15),
                valueColor: AlwaysStoppedAnimation(region.color))),
          ])),
        const SizedBox(width: 12),
        Column(children: [
          Text('$record', style: TextStyle(color: region.color,
              fontSize: 20, fontWeight: FontWeight.w900)),
          Text('/$total', style: TextStyle(
              color: Colors.white.withAlpha(110), fontSize: 11)),
        ]),
      ]));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Partida
// ─────────────────────────────────────────────────────────────────────────────
class _NameGame extends StatefulWidget {
  final NameRegion region;
  const _NameGame({required this.region});
  @override
  State<_NameGame> createState() => _NameGameState();
}

class _NameGameState extends State<_NameGame> {
  final _auth  = AuthService();
  final _ctrl  = TextEditingController();
  final _focus = FocusNode();

  late final Map<String, String> _lookup;   // texto normalizado → país
  late final List<String> _sorted;          // orden alfabético para la rejilla
  final Set<String> _found = {};
  String? _last;
  Timer? _timer, _debounce;
  late int _left;
  bool _ended = false;

  NameRegion get _r => widget.region;

  @override
  void initState() {
    super.initState();
    final inRegion = _r.countries.toSet();
    final loc = context.read<LanguageProvider>().loc;
    _lookup = {
      // Vale escribir en español o en el idioma de la app
      for (final c in _r.countries) normalizeName(loc.countryL(c)): c,
      for (final c in _r.countries) normalizeName(c): c,
      for (final e in kCountryAliases.entries)
        if (inRegion.contains(e.value)) e.key: e.value,
    };
    _sorted = [..._r.countries]
      ..sort((a, b) => normalizeName(loc.countryL(a))
          .compareTo(normalizeName(loc.countryL(b))));
    _start();
  }

  void _start() {
    _timer?.cancel();
    _left = _r.seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _left--);
      if (_left <= 0) _end();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _accept(String country) {
    _debounce?.cancel();
    HapticFeedback.selectionClick();
    setState(() { _found.add(country); _last = country; });
    _ctrl.clear();
    if (_found.length == _r.countries.length) _end();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final k   = normalizeName(text);
    final hit = _lookup[k];
    if (hit == null || _found.contains(hit)) return;
    // Si lo escrito es el principio de otro país pendiente (Guinea →
    // Guinea Ecuatorial, Níger → Nigeria, Sudán → Sudán del Sur…),
    // esperamos un momento por si el jugador sigue escribiendo.
    final ambiguous = _lookup.entries.any((e) =>
        e.key.length > k.length && e.key.startsWith(k) &&
        !_found.contains(e.value));
    if (!ambiguous) {
      _accept(hit);
    } else {
      _debounce = Timer(const Duration(milliseconds: 1100), () {
        if (mounted && normalizeName(_ctrl.text) == k) _accept(hit);
      });
    }
  }

  void _onSubmitted(String text) {
    final hit = _lookup[normalizeName(text)];
    if (hit != null && !_found.contains(hit)) _accept(hit);
    _focus.requestFocus();
  }

  Future<void> _end() async {
    if (_ended) return;
    _timer?.cancel();
    _debounce?.cancel();
    _focus.unfocus();
    setState(() => _ended = true);

    final score = _found.length;
    final total = _r.countries.length;
    final key   = RecordKeys.nameRegion(_r.id);
    final prev  = await _auth.getRecord(key);
    final isNew = await _auth.saveRecord(key, score);
    if (!mounted) return;

    // Dejamos ver un momento los que faltaban (en rojo) antes del diálogo
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final loc = context.read<LanguageProvider>().loc;
    final rName = loc.continentName(_r.title);
    final again = await showGameOver(context,
      emoji: _r.emoji,
      title: score == total
          ? loc.regionComplete(rName) : '${loc.modeAtlas} · $rName',
      score: '$score/$total',
      subtitle: loc.percentOfCountries((score * 100 / total).round()),
      accent: _r.color,
      record: isNew ? score : prev, newRecord: isNew,
      stats: [
        ('✅', '$score', loc.statNamed),
        ('❓', '${total - score}', loc.statMissing),
        ('⏱️', _usedTime, loc.statTime),
      ]);
    if (!mounted) return;
    if (again == true) {
      setState(() { _found.clear(); _last = null; _ended = false; });
      _ctrl.clear();
      _start();
    }
    // Si elige «Salir» se queda viendo el resultado; vuelve con la flecha.
  }

  String get _usedTime {
    final used = _r.seconds - _left.clamp(0, _r.seconds).toInt();
    return '${used ~/ 60}:${(used % 60).toString().padLeft(2, '0')}';
  }

  String get _clock {
    final m = (_left ~/ 60).toString();
    final s = (_left % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _r.countries.length;
    final low   = _left <= 30 && !_ended;
    final loc   = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: _r.color, showCompass: false,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.continentName(_r.title),
            subtitle: loc.modeAtlas,
            emoji: _r.emoji, accent: _r.color,
            actions: [
              GeoChip(
                leading: Icon(Icons.timer_rounded, size: 14,
                    color: low ? Colors.redAccent : Colors.white70),
                label: _clock,
                color: low ? Colors.redAccent : Colors.white70),
            ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Column(children: [
              // Progreso
              Row(children: [
                Text('${_found.length}', style: TextStyle(color: _r.color,
                    fontSize: 24, fontWeight: FontWeight.w900)),
                Text(' / $total', style: TextStyle(
                    color: Colors.white.withAlpha(140), fontSize: 15,
                    fontWeight: FontWeight.w700)),
                const SizedBox(width: 12),
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _found.length / total, minHeight: 8,
                    backgroundColor: Colors.white.withAlpha(15),
                    valueColor: AlwaysStoppedAnimation(_r.color)))),
                const SizedBox(width: 10),
                if (!_ended)
                  TextButton(
                    onPressed: _end,
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero),
                    child: Text(loc.giveUp, style: const TextStyle(
                        color: Colors.redAccent, fontSize: 12,
                        fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 10),
              // Campo de texto
              if (!_ended)
                Container(
                  decoration: BoxDecoration(
                    color: Geo.bgInput,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _r.color.withAlpha(140),
                        width: 1.5)),
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    onChanged: _onChanged,
                    onSubmitted: _onSubmitted,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w700),
                    cursorColor: _r.color,
                    decoration: InputDecoration(
                      hintText: loc.typeCountry,
                      hintStyle: TextStyle(
                          color: Colors.white.withAlpha(70)),
                      prefixIcon: Icon(Icons.edit_rounded,
                          color: _r.color, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14)),
                  ))
              else
                GeoCard(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    loc.missingInRed,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withAlpha(170),
                        fontSize: 12.5))),
              SizedBox(
                height: 26,
                child: _last == null || _ended
                    ? null
                    : Center(child: Text(
                        '✓ ${QuizFactory.flagOf(_last!)} '
                        '${loc.countryL(_last!)}',
                        style: const TextStyle(color: Colors.greenAccent,
                            fontSize: 13, fontWeight: FontWeight.w800)))),
            ])),
          // Rejilla de países
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: Wrap(
              spacing: 6, runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final c in _sorted) _chip(c),
              ]))),
        ])),
      ),
    );
  }

  Widget _chip(String c) {
    final found   = _found.contains(c);
    final missing = _ended && !found;
    final color = found
        ? Colors.greenAccent
        : missing ? Colors.redAccent : Colors.white24;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: found
            ? Colors.green.withAlpha(35)
            : missing ? Colors.red.withAlpha(30) : Geo.bgCard.withAlpha(200),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(found || missing ? 160 : 50))),
      child: Text(
        found || missing
            ? '${QuizFactory.flagOf(c)} '
              '${context.read<LanguageProvider>().loc.countryL(c)}'
            : '• • •',
        style: TextStyle(
            color: found || missing ? color : Colors.white24,
            fontSize: 12, fontWeight: FontWeight.w700)));
  }
}