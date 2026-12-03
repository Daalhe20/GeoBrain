import 'dart:math';
import '../data/borders_data.dart';
import '../data/regions_data.dart';
import '../data/silhouettes_data.dart';
import '../data/world_data.dart';
import '../data/world_market_data.dart';
import '../data/worldle_data.dart';
import 'app_localizations.dart';
import 'app_localizations_extra.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Generador de preguntas para los modos rápidos (Reto diario, Banderas al
//  revés, Verdadero o falso…). Con la misma semilla genera siempre las mismas
//  preguntas: así el Reto diario es igual para todos los jugadores.
// ─────────────────────────────────────────────────────────────────────────────

enum QuizKind {
  flagToCountry, countryToFlag, capital, population, currency, language,
  neighbor, silhouette,
}

class QuizQuestion {
  final QuizKind kind;
  final String prompt;         // "¿De qué país es esta bandera?"
  final String subject;        // lo que se muestra en grande
  final bool subjectIsEmoji;
  final List<String> options;
  final bool optionsAreEmoji;
  final int correct;           // índice de la opción correcta
  final String explanation;    // se muestra tras responder
  final String? silhouette;    // país cuya silueta se dibuja (modo Siluetas)

  const QuizQuestion({
    required this.kind, required this.prompt, required this.subject,
    required this.subjectIsEmoji, required this.options,
    required this.optionsAreEmoji, required this.correct,
    required this.explanation, this.silhouette,
  });
}

class TFStatement {
  final String text;
  final String? emoji;   // bandera u otro emoji grande (opcional)
  final bool isTrue;
  final String truth;    // la versión correcta, para mostrar tras fallar
  const TFStatement(this.text, this.emoji, this.isTrue, this.truth);
}

class QuizFactory {
  final Random rng;
  /// Idioma de los enunciados (los nombres de países siguen los datos).
  final AppLocalizations loc;
  QuizFactory([int? seed, this.loc = const AppLocalizations('es')])
      : rng = Random(seed);

  /// Nombre del país traducido (los datos están en español).
  String _n(String es) => loc.countryL(es);

  // Índices de opciones incorrectas con valores distintos entre sí y del correcto
  List<String> _wrong(int count, int total, String Function(int) value,
      String correctValue) {
    final out = <String>{};
    var guard = 0;
    while (out.length < count && guard++ < 500) {
      final v = value(rng.nextInt(total));
      if (v != correctValue) out.add(v);
    }
    return out.toList();
  }

  QuizQuestion _build(QuizKind kind, String prompt, String subject,
      bool subjEmoji, String correct, List<String> wrong, bool optEmoji,
      String explanation) {
    final opts = [...wrong];
    final idx  = rng.nextInt(wrong.length + 1);
    opts.insert(idx, correct);
    return QuizQuestion(
      kind: kind, prompt: prompt, subject: subject, subjectIsEmoji: subjEmoji,
      options: opts, optionsAreEmoji: optEmoji, correct: idx,
      explanation: explanation);
  }

  // ── Preguntas ──────────────────────────────────────────────────────────────
  QuizQuestion flagToCountry() {
    final c = rng.nextInt(WorldData.length);
    return _build(QuizKind.flagToCountry, loc.qFlagToCountry,
        WorldData.flag(c), true, _n(WorldData.country(c)),
        _wrong(3, WorldData.length, WorldData.country, WorldData.country(c))
            .map(_n).toList(),
        false, '${WorldData.flag(c)} ${_n(WorldData.country(c))}');
  }

  QuizQuestion countryToFlag() {
    final c = rng.nextInt(WorldData.length);
    return _build(QuizKind.countryToFlag, loc.qCountryToFlag,
        _n(WorldData.country(c)), false, WorldData.flag(c),
        _wrong(3, WorldData.length, WorldData.flag, WorldData.flag(c)),
        true, '${WorldData.flag(c)} ${_n(WorldData.country(c))}');
  }

  QuizQuestion capital() {
    final c = rng.nextInt(WorldData.length);
    return _build(QuizKind.capital, loc.qCapital,
        '${WorldData.flag(c)} ${_n(WorldData.country(c))}', false,
        WorldData.capital(c),
        _wrong(3, WorldData.length, WorldData.capital, WorldData.capital(c)),
        false, loc.capitalIs(_n(WorldData.country(c)), WorldData.capital(c)));
  }

  QuizQuestion population() {
    final list = kWMCountries;
    final a = list[rng.nextInt(list.length)];
    WMCountry b;
    do {
      b = list[rng.nextInt(list.length)];
    } while (b.name == a.name || b.population == a.population);
    final winner = a.population > b.population ? a : b;
    final loser  = winner == a ? b : a;
    return _build(QuizKind.population, loc.qPopulation,
        '👥', true, '${winner.flag} ${_n(winner.name)}',
        ['${loser.flag} ${_n(loser.name)}'], false,
        '${_n(winner.name)}: ${winner.populationFormatted} · '
        '${_n(loser.name)}: ${loser.populationFormatted}');
  }


  QuizQuestion currency() {
    final list = WorldleData.countries;
    final c = list[rng.nextInt(list.length)];
    return _build(QuizKind.currency, loc.qCurrency,
        '${c.flag} ${_n(c.name)}', false, c.currency,
        _wrong(3, list.length, (i) => list[i].currency, c.currency),
        false, loc.paysWith(_n(c.name), c.currency));
  }

  QuizQuestion language() {
    final list = WorldleData.countries;
    final c = list[rng.nextInt(list.length)];
    return _build(QuizKind.language, loc.qLanguage,
        '${c.flag} ${_n(c.name)}', false, c.language,
        _wrong(3, list.length, (i) => list[i].language, c.language),
        false, loc.speaks(_n(c.name), c.language));
  }

  // ── Vecinos ────────────────────────────────────────────────────────────────
  static final Map<String, String> _flagByName = {
    for (final c in WorldData.countries) c[0]: c[2],
  };
  static String flagOf(String name) => _flagByName[name] ?? '🏳️';

  /// "¿Qué país tiene frontera con X?". Las opciones falsas son, si se
  /// puede, vecinos de sus vecinos: están cerca pero NO tocan a X.
  QuizQuestion neighbor() {
    final keys = kBorders.keys.toList();
    final name = keys[rng.nextInt(keys.length)];
    final ns   = kBorders[name]!;
    final correct = ns[rng.nextInt(ns.length)];

    final near = <String>{
      for (final n in ns) ...(kBorders[n] ?? const <String>[]),
    }..removeAll(ns)..remove(name);
    final pool = near.toList()..shuffle(rng);
    final wrong = pool.take(3).toList();
    var guard = 0;
    while (wrong.length < 3 && guard++ < 500) {
      final c = WorldData.country(rng.nextInt(WorldData.length));
      if (c != name && !ns.contains(c) && !wrong.contains(c)) wrong.add(c);
    }
    return _build(QuizKind.neighbor, loc.qNeighbor,
        '${flagOf(name)} ${_n(name)}', false,
        '${flagOf(correct)} ${_n(correct)}',
        [for (final w in wrong) '${flagOf(w)} ${_n(w)}'], false,
        loc.neighborsOf(_n(name), ns.map(_n).join(', ')));
  }

  // ── Siluetas ───────────────────────────────────────────────────────────────
  /// Región de cada país con silueta (para que las opciones falsas sean
  /// del mismo continente y no resulte demasiado fácil).
  static final Map<String, List<String>> _silRegion = () {
    final m = <String, List<String>>{};
    for (final r in kNameRegions) {
      if (r.id == 'mundo') continue;
      final same = r.countries.where(kSilhouettes.containsKey).toList();
      for (final c in same) {
        m.putIfAbsent(c, () => same);
      }
    }
    return m;
  }();

  QuizQuestion silhouette() {
    final all  = kSilhouettes.keys.toList();
    final name = all[rng.nextInt(all.length)];
    final pool = <String>[...(_silRegion[name] ?? all)]
      ..remove(name)..shuffle(rng);
    final wrong = pool.take(3).toList();
    var guard = 0;
    while (wrong.length < 3 && guard++ < 500) {
      final c = all[rng.nextInt(all.length)];
      if (c != name && !wrong.contains(c)) wrong.add(c);
    }
    final opts = <String>[...wrong];
    final idx  = rng.nextInt(4);
    opts.insert(idx, name);
    return QuizQuestion(
      kind: QuizKind.silhouette,
      prompt: loc.qSilhouette,
      subject: name, subjectIsEmoji: false,
      options: [for (final o in opts) _n(o)],
      optionsAreEmoji: false, correct: idx,
      explanation: '${flagOf(name)} ${_n(name)}',
      silhouette: name);
  }

  /// Moneda o idioma, al azar.
  QuizQuestion currencyOrLanguage() =>
      rng.nextBool() ? currency() : language();

  QuizQuestion byKind(QuizKind k) {
    switch (k) {
      case QuizKind.flagToCountry: return flagToCountry();
      case QuizKind.countryToFlag: return countryToFlag();
      case QuizKind.capital:       return capital();
      case QuizKind.population:    return population();
      case QuizKind.currency:      return currency();
      case QuizKind.language:      return language();
      case QuizKind.neighbor:      return neighbor();
      case QuizKind.silhouette:    return silhouette();
    }
  }

  /// Las 10 preguntas del Reto diario (usar con la semilla del día).
  List<QuizQuestion> dailySet() => [
    QuizKind.flagToCountry, QuizKind.capital,       QuizKind.population,
    QuizKind.countryToFlag, QuizKind.currency,      QuizKind.flagToCountry,
    QuizKind.language,      QuizKind.capital,       QuizKind.population,
    QuizKind.countryToFlag,
  ].map(byKind).toList();

  // ── Verdadero o falso ─────────────────────────────────────────────────────
  static const _continents = ['Europa', 'Asia', 'África', 'América', 'Oceanía'];

  TFStatement statement() {
    final truth = rng.nextBool();
    switch (rng.nextInt(6)) {
      case 0: // Capital
        final c = rng.nextInt(WorldData.length);
        final shown = truth ? WorldData.capital(c)
            : _wrong(1, WorldData.length, WorldData.capital,
                WorldData.capital(c)).first;
        return TFStatement(
            loc.capitalIs(_n(WorldData.country(c)), shown),
            WorldData.flag(c), truth,
            loc.capitalIs(_n(WorldData.country(c)), WorldData.capital(c)));
      case 1: // Bandera
        final c = rng.nextInt(WorldData.length);
        final shown = truth ? WorldData.flag(c)
            : _wrong(1, WorldData.length, WorldData.flag,
                WorldData.flag(c)).first;
        return TFStatement(loc.tfFlag(_n(WorldData.country(c))),
            shown, truth,
            loc.tfFlagTruth(_n(WorldData.country(c)), WorldData.flag(c)));
      case 2: // Continente
        final w = kWMCountries[rng.nextInt(kWMCountries.length)];
        final others = _continents.where((x) => x != w.continent).toList();
        final shown = truth ? w.continent
            : others[rng.nextInt(others.length)];
        return TFStatement(
            loc.tfContinent(_n(w.name), loc.continentName(shown)), w.flag, truth,
            loc.tfContinent(_n(w.name), loc.continentName(w.continent)));
      case 3: // Población
        final a = kWMCountries[rng.nextInt(kWMCountries.length)];
        WMCountry b;
        do {
          b = kWMCountries[rng.nextInt(kWMCountries.length)];
        } while (b.name == a.name || b.population == a.population);
        return TFStatement(
            loc.tfMorePeople(_n(a.name), _n(b.name)),
            '${a.flag} ${b.flag}', a.population > b.population,
            '${_n(a.name)}: ${a.populationFormatted} · '
            '${_n(b.name)}: ${b.populationFormatted}');
      case 4: // Moneda
        final list = WorldleData.countries;
        final c = list[rng.nextInt(list.length)];
        final shown = truth ? c.currency
            : _wrong(1, list.length, (i) => list[i].currency, c.currency).first;
        return TFStatement(loc.paysWith(_n(c.name), shown), c.flag, truth,
            loc.paysWith(_n(c.name), c.currency));
      default: // Idioma
        final list = WorldleData.countries;
        final c = list[rng.nextInt(list.length)];
        final shown = truth ? c.language
            : _wrong(1, list.length, (i) => list[i].language, c.language).first;
        return TFStatement(loc.speaks(_n(c.name), shown),
            c.flag, truth,
            loc.speaks(_n(c.name), c.language));
    }
  }

  // ── Ordena ────────────────────────────────────────────────────────────────
  /// [n] países con poblaciones distintas, desordenados.
  List<WMCountry> orderRound(int n) {
    final pool = [...kWMCountries]..shuffle(rng);
    final picked = <WMCountry>[];
    for (final c in pool) {
      if (picked.every((p) => p.population != c.population)) picked.add(c);
      if (picked.length == n) break;
    }
    // Evita que salgan ya ordenados
    while (_isSorted(picked)) {
      picked.shuffle(rng);
    }
    return picked;
  }

  static bool _isSorted(List<WMCountry> l) {
    for (int i = 0; i < l.length - 1; i++) {
      if (l[i].population < l[i + 1].population) return false;
    }
    return true;
  }
}