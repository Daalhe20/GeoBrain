import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/world_market_data.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../services/quiz_factory.dart';
import '../widgets/game_widgets.dart';
import '../widgets/geo_ui.dart';

/// Censo: arrastra los países de más a menos habitantes.
/// Rondas de 3 países, luego 4 (desde la racha 3) y 5 (desde la racha 6).
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});
  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static const _accent = Color(0xFFFF9800);

  final _auth = AuthService();
  QuizFactory _factory = QuizFactory();
  List<WMCountry> _items = [];
  int  _streak = 0, _record = 0;
  bool _checked = false, _ok = false;

  int get _size => _streak < 3 ? 3 : _streak < 6 ? 4 : 5;

  List<WMCountry> get _sorted =>
      [..._items]..sort((a, b) => b.population.compareTo(a.population));

  @override
  void initState() {
    super.initState();
    _items = _factory.orderRound(_size);
    _auth.getRecord(RecordKeys.order).then((r) {
      if (mounted) setState(() => _record = r);
    });
  }

  void _reorder(int oldIdx, int newIdx) {
    if (_checked) return;
    setState(() {
      if (newIdx > oldIdx) newIdx--;
      final it = _items.removeAt(oldIdx);
      _items.insert(newIdx, it);
    });
  }

  void _check() {
    final sorted = _sorted;
    var ok = true;
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].name != sorted[i].name) { ok = false; break; }
    }
    ok ? HapticFeedback.mediumImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _checked = true; _ok = ok;
      if (ok) _streak++;
    });
  }

  void _next() => setState(() {
    _items = _factory.orderRound(_size);
    _checked = false; _ok = false;
  });

  Future<void> _gameOver() async {
    final isNew = await _auth.saveRecord(RecordKeys.order, _streak);
    if (isNew) _record = _streak;
    if (!mounted) return;
    final sorted = _sorted;
    final loc = context.read<LanguageProvider>().loc;
    final again = await showGameOver(context,
      emoji: '🔢',
      title: loc.modeCensus,
      score: '$_streak',
      subtitle: _streak == 1 ? loc.perfectRound : loc.perfectRounds,
      accent: _accent, record: _record, newRecord: isNew,
      stats: [
        ('🔥', '$_streak', loc.statRounds),
        ('🌍', '${_items.length}', loc.statPerRound),
      ],
      extra: Column(children: [
        Text(loc.correctOrderWas, style: TextStyle(
            color: Colors.white.withAlpha(140), fontSize: 12)),
        const SizedBox(height: 6),
        for (int i = 0; i < sorted.length; i++)
          Text('${i + 1}. ${sorted[i].flag} ${loc.countryL(sorted[i].name)} · '
              '${sorted[i].populationFormatted}',
              style: const TextStyle(color: Colors.white,
                  fontSize: 13, fontWeight: FontWeight.w700)),
      ]));
    if (!mounted) return;
    if (again == true) {
      setState(() {
        _factory = QuizFactory();
        _streak = 0;
        _items = _factory.orderRound(_size);
        _checked = false; _ok = false;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _checked ? _sorted : const <WMCountry>[];
    final loc = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: _accent,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.modeCensus,
            subtitle: loc.recordValue(_record),
            emoji: '🔢', accent: _accent,
            actions: [GeoChip.emoji('🔥', '$_streak', _accent)]),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              child: Column(children: [
                GeoCard(
                  accent: _accent,
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const Text('👥', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(
                      loc.censusInstructions,
                      style: TextStyle(color: Colors.white.withAlpha(200),
                          fontSize: 13, height: 1.35,
                          fontWeight: FontWeight.w600))),
                    GeoChip.emoji('🌍', loc.nCountries(_size), Colors.white60),
                  ])),
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.arrow_upward_rounded,
                      color: Colors.white38, size: 16),
                  const SizedBox(width: 4),
                  Text(loc.moreInhabitants, style: TextStyle(
                      color: Colors.white.withAlpha(110), fontSize: 11)),
                ]),
                const SizedBox(height: 6),
                Expanded(child: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: _items.length,
                  onReorder: _reorder,
                  proxyDecorator: (child, i, anim) => Material(
                      color: Colors.transparent,
                      child: ScaleTransition(
                          scale: Tween(begin: 1.0, end: 1.04).animate(anim),
                          child: child)),
                  itemBuilder: (ctx, i) {
                    final c = _items[i];
                    final state = !_checked
                        ? OptionState.idle
                        : c.name == sorted[i].name
                            ? OptionState.correct : OptionState.wrong;
                    return ReorderableDragStartListener(
                      key: ValueKey(c.name),
                      index: i,
                      enabled: !_checked,
                      child: _CountryRow(
                          position: i + 1, country: c, state: state,
                          reveal: _checked));
                  })),
                Row(children: [
                  const Icon(Icons.arrow_downward_rounded,
                      color: Colors.white38, size: 16),
                  const SizedBox(width: 4),
                  Text(loc.fewerInhabitants, style: TextStyle(
                      color: Colors.white.withAlpha(110), fontSize: 11)),
                ]),
                const SizedBox(height: 14),
                if (!_checked)
                  GeoButton(label: loc.checkBtn, icon: Icons.check_rounded,
                      colors: const [Color(0xFFFFB74D), _accent,
                          Color(0xFFE65100)],
                      onPressed: _check)
                else if (_ok)
                  GeoButton(label: loc.perfectNextRound,
                      icon: Icons.arrow_forward_rounded,
                      colors: const [Color(0xFF66BB6A), Color(0xFF2E7D32)],
                      onPressed: _next)
                else
                  GeoButton(label: loc.seeResult,
                      icon: Icons.flag_rounded,
                      colors: const [Color(0xFFEF5350), Color(0xFFB71C1C)],
                      onPressed: _gameOver),
              ]),
            ),
          ))),
        ])),
      ),
    );
  }
}

class _CountryRow extends StatelessWidget {
  final int position;
  final WMCountry country;
  final OptionState state;
  final bool reveal;
  const _CountryRow({required this.position, required this.country,
      required this.state, required this.reveal});

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      OptionState.correct => Colors.greenAccent,
      OptionState.wrong   => Colors.redAccent,
      _                   => Geo.border,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: state == OptionState.idle
            ? Geo.bgCard.withAlpha(240) : color.withAlpha(30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.6)),
      child: Row(children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFF9800).withAlpha(30),
            border: Border.all(color: const Color(0xFFFF9800).withAlpha(120))),
          child: Center(child: Text('$position', style: const TextStyle(
              color: Color(0xFFFFB74D), fontWeight: FontWeight.w900)))),
        const SizedBox(width: 12),
        Text(country.flag, style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 10),
        Expanded(child: Text(
            context.watch<LanguageProvider>().loc.countryL(country.name),
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 16,
                fontWeight: FontWeight.w800))),
        if (reveal)
          Text(country.populationFormatted, style: TextStyle(color: color,
              fontSize: 15, fontWeight: FontWeight.w900))
        else
          const Icon(Icons.drag_indicator_rounded, color: Colors.white38),
      ]));
  }
}