import 'package:flutter/material.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';

enum GameCategory { gallery, animals }

extension GameCategoryX on GameCategory {
  String get id {
    switch (this) {
      case GameCategory.gallery: return 'gallery';
      case GameCategory.animals: return 'animals';
    }
  }
  String get displayName {
    switch (this) {
      case GameCategory.gallery: return 'Mi Galería';
      case GameCategory.animals: return 'Animales';
    }
  }
  String get subtitle {
    switch (this) {
      case GameCategory.gallery: return 'Usa tus propias fotos';
      case GameCategory.animals: return 'Animales salvajes';
    }
  }
  /// Nombre traducido al idioma de la app.
  String label(AppLocalizations l) => switch (this) {
    GameCategory.gallery => l.catGallery,
    GameCategory.animals => l.catAnimals,
  };
  /// Subtítulo traducido al idioma de la app.
  String labelSub(AppLocalizations l) => switch (this) {
    GameCategory.gallery => l.catGallerySub,
    GameCategory.animals => l.catAnimalsSub,
  };
  String get emoji {
    switch (this) {
      case GameCategory.gallery: return '🖼️';
      case GameCategory.animals: return '🦁';
    }
  }
  List<Color> get gradient {
    switch (this) {
      case GameCategory.gallery: return [const Color(0xFFe94560), const Color(0xFF9B1B30)];
      case GameCategory.animals: return [const Color(0xFF2E7D32), const Color(0xFF1B5E20)];
    }
  }
  Color get accentColor {
    switch (this) {
      case GameCategory.gallery: return const Color(0xFFe94560);
      case GameCategory.animals: return const Color(0xFF66BB6A);
    }
  }
  String get levelKey  => '${id}_currentLevel';
  String get starsKey  => '${id}_levelStars';
  String get totalKey  => '${id}_totalStars';
}

class CategoryPhotos {

  static String wikiApiUrl(String wikiTitle) {
    final encoded = Uri.encodeComponent(wikiTitle);
    return 'https://en.wikipedia.org/api/rest_v1/page/summary/$encoded';
  }

  static const List<List<String>> _animalsData = [
    // 1–10
    ['León',             'Lion'],
    ['Tigre',            'Tiger'],
    ['Leopardo',         'Leopard'],
    ['Elefante',         'African_elephant'],
    ['Jirafa',           'Giraffe'],
    ['Cebra',            'Zebra'],
    ['Rinoceronte',      'Rhinoceros'],
    ['Hipopótamo',       'Hippopotamus'],
    ['Guepardo',         'Cheetah'],
    ['Jaguar',           'Jaguar'],
    // 11–20
    ['Oso Panda',        'Giant_panda'],
    ['Oso Polar',        'Polar_bear'],
    ['Gorila',           'Gorilla'],
    ['Chimpancé',        'Chimpanzee'],
    ['Orangután',        'Orangutan'],
    ['Koala',            'Koala'],
    ['Canguro',          'Kangaroo'],
    ['Lobo',             'Wolf'],
    ['Zorro',            'Red_fox'],
    ['Lince',            'Lynx'],
    // 21–30
    ['Águila',           'Bald_eagle'],
    ['Búho',             'Owl'],
    ['Flamenco',         'Flamingo'],
    ['Tucán',            'Toucan'],
    ['Loro',             'Parrot'],
    ['Pingüino',         'Penguin'],
    ['Pavo Real',        'Peafowl'],
    ['Colibrí',          'Hummingbird'],
    ['Pelícano',         'Pelican'],
    ['Cigüeña',          'White_stork'],
    // 31–40
    ['Ballena Azul',     'Blue_whale'],
    ['Delfín',           'Dolphin'],
    ['Tiburón Blanco',   'Great_white_shark'],
    ['Pulpo',            'Octopus'],
    ['Tortuga Marina',   'Sea_turtle'],
    ['Foca',             'Pinniped'],
    ['Orca',             'Orca'],
    ['Manta Raya',       'Manta_ray'],
    ['Cocodrilo',        'Crocodile'],
    ['Anaconda',         'Green_anaconda'],
    // 41–50
    ['Camello',          'Camel'],
    ['Bisonte',          'American_bison'],
    ['Reno',             'Reindeer'],
    ['Alce',             'Moose'],
    ['Ciervo',           'Red_deer'],
    ['Mapache',          'Raccoon'],
    ['Nutria Marina',    'Sea_otter'],
    ['Iguana',           'Green_iguana'],
    ['Camaleón',         'Chameleon'],
    ['Rana',             'Tree_frog'],
    // 51–60
    ['Mariposa Monarca', 'Monarch_butterfly'],
    ['Libélula',         'Dragonfly'],
    ['Abeja',            'Honey_bee'],
    ['Mantis Religiosa', 'Praying_mantis'],
    ['Escorpión',        'Scorpion'],
    ['Araña',            'Spider'],
    ['Cangrejo',         'Crab'],
    ['Langosta',         'Lobster'],
    ['Medusa',           'Jellyfish'],
    ['Estrella de Mar',  'Starfish'],
    // 61–70
    ['Caballo',          'Horse'],
    ['Toro',             'Bull'],
    ['Oveja',            'Sheep'],
    ['Cabra',            'Goat'],
    ['Llama',            'Llama'],
    ['Alpaca',           'Alpaca'],
    ['Cóndor',           'Andean_condor'],
    ['Tapir',            'Tapir'],
    ['Armadillo',        'Armadillo'],
    ['Perezoso',         'Sloth'],
    // 71–80
    ['Mandril',          'Mandrill'],
    ['Babuino',          'Baboon'],
    ['Lémur',            'Ring-tailed_lemur'],
    ['Suricata',         'Meerkat'],
    ['Wombat',           'Wombat'],
    ['Ornitorrinco',     'Platypus'],
    ['Quokka',           'Quokka'],
    ['Axolote',          'Axolotl'],
    ['Zorro Fennec',     'Fennec_fox'],
    ['Pangolín',         'Pangolin'],
    // 81–90
    ['Narval',           'Narwhal'],
    ['Manatí',           'Manatee'],
    ['Beluga',           'Beluga_whale'],
    ['Cachalote',        'Sperm_whale'],
    ['Pez Payaso',       'Clownfish'],
    ['Pez Globo',        'Pufferfish'],
    ['Caballito de Mar', 'Seahorse'],
    ['Calamar',          'Squid'],
    ['Morsa',            'Walrus'],
    ['Okapi',            'Okapi'],
    // 91–100
    ['Dragón de Komodo', 'Komodo_dragon'],
    ['Gecko',            'Gecko'],
    ['Cobra Real',       'King_cobra'],
    ['Pitón Reticulada', 'Reticulated_python'],
    ['Dingo',            'Dingo'],
    ['Coyote',           'Coyote'],
    ['Puma',             'Cougar'],
    ['Oso Hormiguero',    'Ant_eater'],
    ['Ocelote',          'Ocelot'],
    ['Lobo Ártico',      'Arctic_wolf'],
  ];

  static String? getPhotoUrl(GameCategory category, int level) {
    final idx = (level - 1).clamp(0, 99);
    switch (category) {
      case GameCategory.gallery: return null;
      case GameCategory.animals: return wikiApiUrl(_animalsData[idx][1]);
    }
  }

  static String? getWikiTitle(GameCategory category, int level) {
    final idx = (level - 1).clamp(0, 99);
    switch (category) {
      case GameCategory.gallery: return null;
      case GameCategory.animals: return _animalsData[idx][1];
    }
  }

  static String? getLevelName(GameCategory category, int level) {
    final idx = (level - 1).clamp(0, 99);
    switch (category) {
      case GameCategory.gallery: return null;
      case GameCategory.animals: return _animalsData[idx][0];
    }
  }

  static List<String> get animalNames => _animalsData.map((e) => e[0]).toList();
}