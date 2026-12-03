import 'dart:math';
import '../data/borders_data.dart';
import '../data/regions_data.dart';
import '../data/silhouettes_data.dart';
import '../data/world_data.dart';
import '../data/world_market_data.dart';
import '../data/worldle_data.dart';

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
  QuizFactory([int? seed]) : rng = Random(seed);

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
    return _build(QuizKind.flagToCountry, '¿De qué país es esta bandera?',
        WorldData.flag(c), true, WorldData.country(c),
        _wrong(3, WorldData.length, WorldData.country, WorldData.country(c)),
        false, '${WorldData.flag(c)} ${WorldData.country(c)}');
  }

  QuizQuestion countryToFlag() {
    final c = rng.nextInt(WorldData.length);
    return _build(QuizKind.countryToFlag, '¿Cuál es la bandera de…?',
        WorldData.country(c), false, WorldData.flag(c),
        _wrong(3, WorldData.length, WorldData.flag, WorldData.flag(c)),
        true, '${WorldData.flag(c)} ${WorldData.country(c)}');
  }

  QuizQuestion capital() {
    final c = rng.nextInt(WorldData.length);
    return _build(QuizKind.capital, '¿Cuál es la capital de…?',
        '${WorldData.flag(c)} ${WorldData.country(c)}', false,
        WorldData.capital(c),
        _wrong(3, WorldData.length, WorldData.capital, WorldData.capital(c)),
        false, 'La capital de ${WorldData.country(c)} es '
            '${WorldData.capital(c)}');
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
    return _build(QuizKind.population, '¿Qué país tiene más habitantes?',
        '👥', true, '${winner.flag} ${winner.name}',
        ['${loser.flag} ${loser.name}'], false,
        '${winner.name}: ${winner.populationFormatted} · '
        '${loser.name}: ${loser.populationFormatted}');
  }

  QuizQuestion currency() {
    final list = WorldleData.countries;
    final c = list[rng.nextInt(list.length)];
    return _build(QuizKind.currency, '¿Qué moneda se usa en…?',
        '${c.flag} ${c.name}', false, c.currency,
        _wrong(3, list.length, (i) => list[i].currency, c.currency),
        false, 'En ${c.name} se paga con: ${c.currency}');
  }

  QuizQuestion language() {
    final list = WorldleData.countries;
    final c = list[rng.nextInt(list.length)];
    return _build(QuizKind.language, '¿Qué idioma se habla en…?',
        '${c.flag} ${c.name}', false, c.language,
        _wrong(3, list.length, (i) => list[i].language, c.language),
        false, 'En ${c.name} se habla principalmente ${c.language}');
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
    return _build(QuizKind.neighbor, '¿Qué país tiene frontera con…?',
        '${flagOf(name)} $name', false,
        '${flagOf(correct)} $correct',
        [for (final w in wrong) '${flagOf(w)} $w'], false,
        'Vecinos de $name: ${ns.join(', ')}');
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
      prompt: '¿De qué país es esta silueta?',
      subject: name, subjectIsEmoji: false,
      options: opts, optionsAreEmoji: false, correct: idx,
      explanation: '${flagOf(name)} $name',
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
            'La capital de ${WorldData.country(c)} es $shown',
            WorldData.flag(c), truth,
            'La capital de ${WorldData.country(c)} es ${WorldData.capital(c)}');
      case 1: // Bandera
        final c = rng.nextInt(WorldData.length);
        final shown = truth ? WorldData.flag(c)
            : _wrong(1, WorldData.length, WorldData.flag,
                WorldData.flag(c)).first;
        return TFStatement('Esta es la bandera de ${WorldData.country(c)}',
            shown, truth,
            'La bandera de ${WorldData.country(c)} es ${WorldData.flag(c)}');
      case 2: // Continente
        final w = kWMCountries[rng.nextInt(kWMCountries.length)];
        final others = _continents.where((x) => x != w.continent).toList();
        final shown = truth ? w.continent
            : others[rng.nextInt(others.length)];
        return TFStatement('${w.name} está en $shown', w.flag, truth,
            '${w.name} está en ${w.continent}');
      case 3: // Población
        final a = kWMCountries[rng.nextInt(kWMCountries.length)];
        WMCountry b;
        do {
          b = kWMCountries[rng.nextInt(kWMCountries.length)];
        } while (b.name == a.name || b.population == a.population);
        return TFStatement(
            '${a.name} tiene más habitantes que ${b.name}',
            '${a.flag} ${b.flag}', a.population > b.population,
            '${a.name}: ${a.populationFormatted} · '
            '${b.name}: ${b.populationFormatted}');
      case 4: // Moneda
        final list = WorldleData.countries;
        final c = list[rng.nextInt(list.length)];
        final shown = truth ? c.currency
            : _wrong(1, list.length, (i) => list[i].currency, c.currency).first;
        return TFStatement('En ${c.name} se paga con: $shown', c.flag, truth,
            'En ${c.name} se paga con: ${c.currency}');
      default: // Idioma
        final list = WorldleData.countries;
        final c = list[rng.nextInt(list.length)];
        final shown = truth ? c.language
            : _wrong(1, list.length, (i) => list[i].language, c.language).first;
        return TFStatement('En ${c.name} se habla principalmente $shown',
            c.flag, truth,
            'En ${c.name} se habla principalmente ${c.language}');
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