import 'package:flutter/material.dart';
import '../data/country_directory.dart';
import '../data/regions_data.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../widgets/geo_ui.dart';
import '../widgets/silhouette_view.dart';

const _kAccent = Color(0xFF8D6E63);

Color _continentColor(CountryInfo c) {
  for (final r in kNameRegions) {
    if (r.id != 'mundo' && c.continents.contains(r.title)) return r.color;
  }
  return Geo.accentL;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Lista de países con buscador y filtro por continente
// ─────────────────────────────────────────────────────────────────────────────
class AlmanacScreen extends StatefulWidget {
  const AlmanacScreen({super.key});
  @override
  State<AlmanacScreen> createState() => _AlmanacScreenState();
}

class _AlmanacScreenState extends State<AlmanacScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _continent; // null = todos

  static final _continents = [
    for (final r in kNameRegions)
      if (r.id != 'mundo') r,
  ];

  List<CountryInfo> get _filtered {
    final loc = context.read<LanguageProvider>().loc;
    final q = normalizeName(_query);
    final list = CountryDirectory.all.where((c) {
      if (_continent != null && !c.continents.contains(_continent)) {
        return false;
      }
      if (q.isEmpty) return true;
      return normalizeName(c.name).contains(q) ||
          normalizeName(loc.countryL(c.name)).contains(q) ||
          normalizeName(c.capital).contains(q);
    }).toList();
    // Orden alfabético según el idioma elegido
    if (loc.languageCode != 'es') {
      list.sort((a, b) => normalizeName(loc.countryL(a.name))
          .compareTo(normalizeName(loc.countryL(b.name))));
    }
    return list;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final loc  = context.watch<LanguageProvider>().loc;

    // Filas con cabeceras de letra
    final rows = <Widget>[];
    String? letter;
    for (int i = 0; i < list.length; i++) {
      final l = normalizeName(loc.countryL(list[i].name))[0].toUpperCase();
      if (l != letter) {
        letter = l;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
          child: Text(l, style: const TextStyle(color: Color(0xFFBCAAA4),
              fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1))));
      }
      final idx = i;
      rows.add(_CountryTile(
        info: list[i],
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => CountryPager(countries: list, initial: idx)))));
    }

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: _kAccent,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.logbook,
            subtitle: loc.countriesOfWorld(CountryDirectory.all.length),
            emoji: '📔', accent: const Color(0xFFBCAAA4)),
          // Buscador
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Geo.bgInput,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Geo.border)),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: Colors.white, fontSize: 15),
                cursorColor: Geo.accentL,
                decoration: InputDecoration(
                  hintText: loc.searchCountryHint,
                  hintStyle: TextStyle(color: Colors.white.withAlpha(70)),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: Colors.white54),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white54),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          }),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14)),
              ))),
          // Filtro por continente
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _filterChip('🌍 ${loc.filterAll}', null, Geo.accentL),
                for (final r in _continents)
                  _filterChip('${r.emoji} ${loc.continentName(r.title)}',
                      r.title, r.color),
              ])),
          const SizedBox(height: 4),
          Expanded(child: list.isEmpty
              ? Center(child: Text(loc.noCountriesWith(_query),
                  style: TextStyle(color: Colors.white.withAlpha(130))))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: rows)),
        ])),
      ),
    );
  }

  Widget _filterChip(String label, String? value, Color color) {
    final sel = _continent == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GeoPressable(
        onTap: () => setState(() => _continent = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: sel ? color.withAlpha(50) : Geo.bgCard.withAlpha(220),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? color : Geo.border,
                width: sel ? 1.6 : 1)),
          child: Text(label, style: TextStyle(
              color: sel ? Colors.white : Colors.white60,
              fontSize: 12.5,
              fontWeight: sel ? FontWeight.w900 : FontWeight.w600)))));
  }
}

class _CountryTile extends StatelessWidget {
  final CountryInfo info;
  final VoidCallback onTap;
  const _CountryTile({required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _continentColor(info);
    final loc   = context.watch<LanguageProvider>().loc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GeoCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          Text(info.flag, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc.countryL(info.name),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 15.5,
                      fontWeight: FontWeight.w800)),
              Text('🏛️ ${info.capital}', maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withAlpha(130),
                      fontSize: 12)),
            ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withAlpha(100))),
            child: Text(info.continents.isEmpty ? '—' : info.continents.first,
                style: TextStyle(color: color, fontSize: 10.5,
                    fontWeight: FontWeight.w800))),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: Colors.white30),
        ])));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Fichas: una página por país, se pasa deslizando
// ─────────────────────────────────────────────────────────────────────────────
class CountryPager extends StatefulWidget {
  final List<CountryInfo> countries;
  final int initial;
  const CountryPager({super.key, required this.countries, required this.initial});
  @override
  State<CountryPager> createState() => _CountryPagerState();
}

class _CountryPagerState extends State<CountryPager> {
  late final PageController _ctrl = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openNeighbor(String name) {
    final i = widget.countries.indexWhere((c) => c.name == name);
    if (i >= 0) {
      _ctrl.animateToPage(i, duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic);
    } else {
      // El vecino no está en la lista filtrada: abrimos con todos
      final all = CountryDirectory.all;
      final j = all.indexWhere((c) => c.name == name);
      if (j >= 0) {
        Navigator.push(context, MaterialPageRoute(
            builder: (_) => CountryPager(countries: all, initial: j)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c     = widget.countries[_index];
    final color = _continentColor(c);
    final total = widget.countries.length;
    final loc   = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: color, showCompass: false,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.countryL(c.name),
            subtitle: loc.pageOf(_index + 1, total),
            emoji: c.flag, accent: color,
            actions: [
              GeoIconButton(
                icon: Icons.chevron_left_rounded,
                onTap: () => _index > 0
                    ? _ctrl.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut)
                    : null),
              const SizedBox(width: 6),
              GeoIconButton(
                icon: Icons.chevron_right_rounded,
                onTap: () => _index < total - 1
                    ? _ctrl.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut)
                    : null),
            ]),
          Expanded(child: PageView.builder(
            controller: _ctrl,
            itemCount: total,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _CountryPage(
                info: widget.countries[i], onNeighbor: _openNeighbor),
          )),
        ])),
      ),
    );
  }
}

class _CountryPage extends StatelessWidget {
  final CountryInfo info;
  final ValueChanged<String> onNeighbor;
  const _CountryPage({required this.info, required this.onNeighbor});

  @override
  Widget build(BuildContext context) {
    final color = _continentColor(info);
    final loc   = context.watch<LanguageProvider>().loc;
    final conts = info.continents.map(loc.continentName).join(' / ');
    String? position;
    if (info.position != null) {
      final parts = info.position!.split(' de ');
      position = parts.length == 2
          ? loc.positionLabel(parts[0], parts[1]) : info.position;
    }
    final facts = <(String, String, String)>[
      ('🏛️', loc.factCapital, info.capital),
      ('🌍', loc.factContinent, conts.isEmpty ? '—' : conts),
      if (info.populationK != null)
        ('👥', loc.factPopulation, loc.populationText(info.populationK!)),
      if (info.populationRank != null)
        ('📊', loc.factWorldRank, loc.rankInhabitants(info.populationRank!)),
      if (info.currency != null) ('💰', loc.factCurrency, info.currency!),
      if (info.language != null) ('🗣️', loc.factLanguage, info.language!),
      if (info.hasCoast != null)
        ('🌊', loc.factCoast,
            info.hasCoast! ? loc.hasCoastYes : loc.hasCoastNo),
      if (position != null) ('🧭', loc.factLocation, position),
      ('🤝', loc.factNeighbors,
          info.neighbors.isEmpty ? loc.noLandNeighbors
                                 : '${info.neighbors.length}'),
    ];

    return Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // ── Portada ─────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withAlpha(90), Geo.bgCard]),
              border: Border.all(color: color.withAlpha(130), width: 1.4),
              boxShadow: [BoxShadow(color: color.withAlpha(40),
                  blurRadius: 20)]),
            child: Row(children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.flag, style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(loc.countryL(info.name), style: const TextStyle(
                        color: Colors.white, fontSize: 26,
                        fontWeight: FontWeight.w900))),
                  Text(info.capital, style: TextStyle(
                      color: Colors.white.withAlpha(170), fontSize: 14,
                      fontWeight: FontWeight.w600)),
                ])),
              if (info.hasSilhouette)
                SizedBox(width: 120, height: 120,
                    child: SilhouetteView(country: info.name, color: color)),
            ])),
          const SizedBox(height: 18),

          // ── Datos ───────────────────────────────────────────────────────
          GeoSectionTitle(loc.sectionProfile, color: color),
          GeoCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              for (int i = 0; i < facts.length; i++) ...[
                if (i > 0)
                  Divider(color: Colors.white.withAlpha(12), height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(children: [
                    SizedBox(width: 30, child: Text(facts[i].$1,
                        style: const TextStyle(fontSize: 18))),
                    Text(facts[i].$2, style: TextStyle(
                        color: Colors.white.withAlpha(140), fontSize: 13)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(facts[i].$3,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 14, fontWeight: FontWeight.w800))),
                  ])),
              ],
            ])),

          // ── Colores de la bandera ───────────────────────────────────────
          if (info.flagColors.isNotEmpty) ...[
            const SizedBox(height: 18),
            GeoSectionTitle(loc.sectionFlagColors, color: color),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final col in info.flagColors)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Geo.bgCard.withAlpha(230),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Geo.border)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 14, height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _flagColor(col),
                        border: Border.all(color: Colors.white38))),
                    const SizedBox(width: 6),
                    Text(loc.flagColorName(col),
                        style: const TextStyle(color: Colors.white70,
                        fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ])),
            ]),
          ],

          // ── Vecinos ─────────────────────────────────────────────────────
          if (info.neighbors.isNotEmpty) ...[
            const SizedBox(height: 18),
            GeoSectionTitle(loc.sectionBordersTap, color: color),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final n in info.neighbors)
                GeoChip(
                  leading: Text(CountryDirectory.byName(n)?.flag ?? '🏳️',
                      style: const TextStyle(fontSize: 14)),
                  label: loc.countryL(n), color: Colors.white70,
                  onTap: () => onNeighbor(n)),
            ]),
          ],
          if (loc.languageCode != 'es') ...[
            const SizedBox(height: 18),
            Text(loc.dataInSpanish, textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withAlpha(90),
                    fontSize: 11, fontStyle: FontStyle.italic)),
          ],
        ]),
    ));
  }

  static Color _flagColor(String name) {
    switch (name) {
      case 'Rojo':     return const Color(0xFFE53935);
      case 'Amarillo': return const Color(0xFFFDD835);
      case 'Verde':    return const Color(0xFF43A047);
      case 'Blanco':   return Colors.white;
      case 'Azul':     return const Color(0xFF1E88E5);
      case 'Negro':    return Colors.black;
      case 'Naranja':  return const Color(0xFFFB8C00);
      case 'Granate':  return const Color(0xFF8D1B3D);
      default:         return Colors.grey;
    }
  }
}