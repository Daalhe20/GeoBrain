import 'borders_data.dart';
import 'regions_data.dart';
import 'silhouettes_data.dart';
import 'world_data.dart';
import 'world_market_data.dart';
import 'worldle_data.dart';

/// Toda la información que tenemos de un país, reunida de los distintos
/// archivos de datos (world_data, world_market_data, worldle_data,
/// borders_data, regions_data y silhouettes_data).
class CountryInfo {
  final String name, capital, flag;
  final List<String> continents;   // 2 para los transcontinentales
  final int? populationK;          // en miles
  final int? populationRank;       // puesto mundial por habitantes
  final String? currency, language, position;
  final List<String> flagColors;
  final bool? hasCoast;
  final List<String> neighbors;
  final bool hasSilhouette;

  const CountryInfo({
    required this.name, required this.capital, required this.flag,
    required this.continents, this.populationK, this.populationRank,
    this.currency, this.language, this.position,
    this.flagColors = const [], this.hasCoast,
    this.neighbors = const [], this.hasSilhouette = false,
  });

  String get continentLabel => continents.join(' / ');

  String? get populationText {
    final p = populationK;
    if (p == null) return null;
    if (p >= 1000000) {
      return '${(p / 1000000).toStringAsFixed(2).replaceAll('.', ',')} mil millones';
    }
    if (p >= 1000) {
      final m = p / 1000;
      return '${m.toStringAsFixed(m >= 100 ? 0 : 1).replaceAll('.', ',')} millones';
    }
    return '${p.toString()} mil';
  }
}

class CountryDirectory {
  static final List<CountryInfo> all = _build();
  static final Map<String, CountryInfo> _byName = {
    for (final c in all) c.name: c,
  };

  static CountryInfo? byName(String name) => _byName[name];

  static List<CountryInfo> _build() {
    // Nombres que cambian entre archivos
    const wmAlias = {
      'eeuu': 'estadosunidos', 'repcheca': 'republicacheca',
      'repdominicana': 'republicadominicana', 'rdcongo': 'congorepdem',
    };
    const wdAlias = {'bangladesh': 'banglades', 'fiji': 'fiyi'};

    final wm = {
      for (final c in kWMCountries)
        (wmAlias[normalizeName(c.name)] ?? normalizeName(c.name)): c,
    };
    final wd = {
      for (final c in WorldleData.countries)
        (wdAlias[normalizeName(c.name)] ?? normalizeName(c.name)): c,
    };

    // Puesto por población
    final byPop = [...kWMCountries]
      ..sort((a, b) => b.population.compareTo(a.population));
    final rank = <String, int>{
      for (int i = 0; i < byPop.length; i++)
        (wmAlias[normalizeName(byPop[i].name)] ??
            normalizeName(byPop[i].name)): i + 1,
    };

    final list = <CountryInfo>[];
    for (int i = 0; i < WorldData.length; i++) {
      final name = WorldData.country(i);
      final key  = normalizeName(name);
      final p = wm[key];
      final w = wd[key];
      final continents = [
        for (final r in kNameRegions)
          if (r.id != 'mundo' && r.countries.contains(name)) r.title,
      ];
      list.add(CountryInfo(
        name: name,
        capital: WorldData.capital(i),
        flag: WorldData.flag(i),
        continents: continents,
        populationK: p?.population,
        populationRank: rank[key],
        currency: w?.currency,
        language: w?.language,
        position: w == null
            ? null
            : '${w.latitudeLabel} de ${w.continentLabel}',
        flagColors: w?.colors ?? const [],
        hasCoast: w?.hasCoast,
        neighbors: kBorders[name] ?? const [],
        hasSilhouette: kSilhouettes.containsKey(name),
      ));
    }
    list.sort((a, b) => normalizeName(a.name).compareTo(normalizeName(b.name)));
    return list;
  }
}