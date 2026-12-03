// ─────────────────────────────────────────────────────────────────────────────
// Traducciones de los modos nuevos y pantallas rediseñadas (es, en, fr, it, de).
// Amplía AppLocalizations sin tocar app_localizations.dart:
//   import '../services/app_localizations_extra.dart';
//   loc.modeMirror, loc.recordValue(5)...
// ─────────────────────────────────────────────────────────────────────────────
import 'app_localizations.dart';

extension GeoL10n on AppLocalizations {
  String _x(Map<String, String> m) => m[languageCode] ?? m['es'] ?? '';

  String recordValue(int n) => _x({
    'es': 'Récord: $n',
    'en': 'Record: $n',
    'fr': 'Record : $n',
    'it': 'Record: $n',
    'de': 'Rekord: $n',
  });
  String yourRecord(int n) => _x({
    'es': 'Tu récord: $n',
    'en': 'Your record: $n',
    'fr': 'Ton record : $n',
    'it': 'Il tuo record: $n',
    'de': 'Dein Rekord: $n',
  });
  String get stampNew => _x({
    'es': 'NUEVO',
    'en': 'NEW',
    'fr': 'NOUVEAU',
    'it': 'NUOVO',
    'de': 'NEUER',
  });
  String get stampRecord => _x({
    'es': 'RÉCORD',
    'en': 'RECORD',
    'fr': 'RECORD',
    'it': 'RECORD',
    'de': 'REKORD',
  });
  String get exitBtn => _x({
    'es': 'Salir',
    'en': 'Exit',
    'fr': 'Quitter',
    'it': 'Esci',
    'de': 'Beenden',
  });
  String get rematchBtn => _x({
    'es': 'Revancha',
    'en': 'Rematch',
    'fr': 'Revanche',
    'it': 'Rivincita',
    'de': 'Revanche',
  });
  String get expeditionSummary => _x({
    'es': 'RESUMEN DE EXPEDICIÓN',
    'en': 'EXPEDITION SUMMARY',
    'fr': 'RÉSUMÉ D\'EXPÉDITION',
    'it': 'RIEPILOGO DELLA SPEDIZIONE',
    'de': 'EXPEDITIONSBERICHT',
  });
  String get phraseNewRecord => _x({
    'es': 'Has movido la frontera de tu récord',
    'en': 'You\'ve pushed back the border of your record',
    'fr': 'Tu as repoussé la frontière de ton record',
    'it': 'Hai spostato il confine del tuo record',
    'de': 'Du hast die Grenze deines Rekords verschoben',
  });
  String get phraseClose => _x({
    'es': '¡Te has quedado a un paso de tu marca!',
    'en': 'Just one step short of your best!',
    'fr': 'Tu étais à un pas de ton record !',
    'it': 'Eri a un passo dal tuo record!',
    'de': 'Nur einen Schritt von deinem Rekord entfernt!',
  });
  String get phrase1 => _x({
    'es': 'Ningún explorador dibujó el mapa a la primera',
    'en': 'No explorer drew the map on the first try',
    'fr': 'Aucun explorateur n\'a dessiné la carte du premier coup',
    'it': 'Nessun esploratore ha disegnato la mappa al primo colpo',
    'de': 'Kein Entdecker hat die Karte beim ersten Versuch gezeichnet',
  });
  String get phrase2 => _x({
    'es': 'Cada partida suma kilómetros a tu brújula',
    'en': 'Every game adds miles to your compass',
    'fr': 'Chaque partie ajoute des kilomètres à ta boussole',
    'it': 'Ogni partita aggiunge chilometri alla tua bussola',
    'de': 'Jedes Spiel bringt deinem Kompass neue Kilometer',
  });
  String get phrase3 => _x({
    'es': 'El mundo es grande: ¡a por la revancha!',
    'en': 'The world is big: go for a rematch!',
    'fr': 'Le monde est grand : à la revanche !',
    'it': 'Il mondo è grande: vai con la rivincita!',
    'de': 'Die Welt ist groß: auf zur Revanche!',
  });
  String get phrase4 => _x({
    'es': 'Hasta Magallanes necesitó varios intentos',
    'en': 'Even Magellan needed several attempts',
    'fr': 'Même Magellan a dû s\'y reprendre',
    'it': 'Anche Magellano ha avuto bisogno di più tentativi',
    'de': 'Selbst Magellan brauchte mehrere Versuche',
  });
  String get statCorrect => _x({
    'es': 'aciertos',
    'en': 'correct',
    'fr': 'réussites',
    'it': 'corrette',
    'de': 'richtig',
  });
  String get statAnswers => _x({
    'es': 'respuestas',
    'en': 'answers',
    'fr': 'réponses',
    'it': 'risposte',
    'de': 'Antworten',
  });
  String get statAccuracy => _x({
    'es': 'precisión',
    'en': 'accuracy',
    'fr': 'précision',
    'it': 'precisione',
    'de': 'Genauigkeit',
  });
  String get statBestStreak => _x({
    'es': 'mejor racha',
    'en': 'best streak',
    'fr': 'meilleure série',
    'it': 'serie migliore',
    'de': 'beste Serie',
  });
  String get statRounds => _x({
    'es': 'rondas',
    'en': 'rounds',
    'fr': 'manches',
    'it': 'round',
    'de': 'Runden',
  });
  String get statPerRound => _x({
    'es': 'países/ronda',
    'en': 'countries/round',
    'fr': 'pays/manche',
    'it': 'paesi/round',
    'de': 'Länder/Runde',
  });
  String get statNamed => _x({
    'es': 'nombrados',
    'en': 'named',
    'fr': 'nommés',
    'it': 'nominati',
    'de': 'genannt',
  });
  String get statMissing => _x({
    'es': 'faltaron',
    'en': 'missed',
    'fr': 'manqués',
    'it': 'mancati',
    'de': 'fehlten',
  });
  String get statTime => _x({
    'es': 'tiempo',
    'en': 'time',
    'fr': 'temps',
    'it': 'tempo',
    'de': 'Zeit',
  });
  String get startBtn => _x({
    'es': 'Empezar',
    'en': 'Start',
    'fr': 'Commencer',
    'it': 'Inizia',
    'de': 'Starten',
  });
  String get swipeHint => _x({
    'es': 'Desliza',
    'en': 'Swipe',
    'fr': 'Glisse',
    'it': 'Scorri',
    'de': 'Wischen',
  });
  String get youSuffix => _x({
    'es': '(tú)',
    'en': '(you)',
    'fr': '(toi)',
    'it': '(tu)',
    'de': '(du)',
  });
  String get correctBang => _x({
    'es': '¡Correcto!',
    'en': 'Correct!',
    'fr': 'Correct !',
    'it': 'Giusto!',
    'de': 'Richtig!',
  });
  String get cancelBtn => _x({
    'es': 'Cancelar',
    'en': 'Cancel',
    'fr': 'Annuler',
    'it': 'Annulla',
    'de': 'Abbrechen',
  });
  String get qFlagToCountry => _x({
    'es': '¿De qué país es esta bandera?',
    'en': 'Which country does this flag belong to?',
    'fr': 'À quel pays appartient ce drapeau ?',
    'it': 'Di quale paese è questa bandiera?',
    'de': 'Zu welchem Land gehört diese Flagge?',
  });
  String get qCountryToFlag => _x({
    'es': '¿Cuál es la bandera de…?',
    'en': 'Which is the flag of…?',
    'fr': 'Quel est le drapeau de… ?',
    'it': 'Qual è la bandiera di…?',
    'de': 'Welche ist die Flagge von…?',
  });
  String get qCapital => _x({
    'es': '¿Cuál es la capital de…?',
    'en': 'What is the capital of…?',
    'fr': 'Quelle est la capitale de… ?',
    'it': 'Qual è la capitale di…?',
    'de': 'Was ist die Hauptstadt von…?',
  });
  String get qPopulation => _x({
    'es': '¿Qué país tiene más habitantes?',
    'en': 'Which country has more inhabitants?',
    'fr': 'Quel pays compte le plus d\'habitants ?',
    'it': 'Quale paese ha più abitanti?',
    'de': 'Welches Land hat mehr Einwohner?',
  });
  String get qCurrency => _x({
    'es': '¿Qué moneda se usa en…?',
    'en': 'Which currency is used in…?',
    'fr': 'Quelle monnaie utilise-t-on en… ?',
    'it': 'Quale moneta si usa in…?',
    'de': 'Welche Währung benutzt man in…?',
  });
  String get qLanguage => _x({
    'es': '¿Qué idioma se habla en…?',
    'en': 'Which language is spoken in…?',
    'fr': 'Quelle langue parle-t-on en… ?',
    'it': 'Che lingua si parla in…?',
    'de': 'Welche Sprache spricht man in…?',
  });
  String get qNeighbor => _x({
    'es': '¿Qué país tiene frontera con…?',
    'en': 'Which country borders…?',
    'fr': 'Quel pays a une frontière avec… ?',
    'it': 'Quale paese confina con…?',
    'de': 'Welches Land grenzt an…?',
  });
  String get qSilhouette => _x({
    'es': '¿De qué país es esta silueta?',
    'en': 'Which country has this shape?',
    'fr': 'À quel pays appartient cette silhouette ?',
    'it': 'Di quale paese è questa sagoma?',
    'de': 'Zu welchem Land gehört dieser Umriss?',
  });
  String capitalIs(String country, String capital) => _x({
    'es': 'La capital de $country es $capital',
    'en': 'The capital of $country is $capital',
    'fr': 'La capitale de $country est $capital',
    'it': 'La capitale di $country è $capital',
    'de': 'Die Hauptstadt von $country ist $capital',
  });
  String paysWith(String country, String value) => _x({
    'es': 'En $country se paga con: $value',
    'en': 'In $country you pay with: $value',
    'fr': 'En $country on paie avec : $value',
    'it': 'In $country si paga con: $value',
    'de': 'In $country zahlt man mit: $value',
  });
  String speaks(String country, String value) => _x({
    'es': 'En $country se habla principalmente $value',
    'en': 'In $country they mainly speak $value',
    'fr': 'En $country on parle surtout $value',
    'it': 'In $country si parla soprattutto $value',
    'de': 'In $country spricht man hauptsächlich $value',
  });
  String neighborsOf(String country, String list) => _x({
    'es': 'Vecinos de $country: $list',
    'en': 'Neighbours of $country: $list',
    'fr': 'Voisins de $country : $list',
    'it': 'Vicini di $country: $list',
    'de': 'Nachbarn von $country: $list',
  });
  String tfFlag(String country) => _x({
    'es': 'Esta es la bandera de $country',
    'en': 'This is the flag of $country',
    'fr': 'Voici le drapeau de $country',
    'it': 'Questa è la bandiera di $country',
    'de': 'Das ist die Flagge von $country',
  });
  String tfFlagTruth(String country, String flag) => _x({
    'es': 'La bandera de $country es $flag',
    'en': 'The flag of $country is $flag',
    'fr': 'Le drapeau de $country est $flag',
    'it': 'La bandiera di $country è $flag',
    'de': 'Die Flagge von $country ist $flag',
  });
  String tfContinent(String country, String continent) => _x({
    'es': '$country está en $continent',
    'en': '$country is in $continent',
    'fr': '$country se trouve en $continent',
    'it': '$country si trova in $continent',
    'de': '$country liegt in $continent',
  });
  String tfMorePeople(String a, String b) => _x({
    'es': '$a tiene más habitantes que $b',
    'en': '$a has more inhabitants than $b',
    'fr': '$a compte plus d\'habitants que $b',
    'it': '$a ha più abitanti di $b',
    'de': '$a hat mehr Einwohner als $b',
  });
  String get modeDaily => _x({
    'es': 'Reto diario',
    'en': 'Daily challenge',
    'fr': 'Défi du jour',
    'it': 'Sfida del giorno',
    'de': 'Tagesaufgabe',
  });
  String get modeMirror => _x({
    'es': 'Espejo',
    'en': 'Mirror',
    'fr': 'Miroir',
    'it': 'Specchio',
    'de': 'Spiegel',
  });
  String get modeMirrorSub => _x({
    'es': 'Te damos el país: elige su bandera',
    'en': 'We give you the country: pick its flag',
    'fr': 'On te donne le pays : choisis son drapeau',
    'it': 'Ti diamo il paese: scegli la bandiera',
    'de': 'Wir nennen das Land: wähle die Flagge',
  });
  String get modeFakeHunter => _x({
    'es': 'Cazabulos',
    'en': 'Fact or Fake',
    'fr': 'Intox',
    'it': 'Bufale',
    'de': 'Faktencheck',
  });
  String get modeFakeHunterSub => _x({
    'es': '¿Verdad o bulo? 60 segundos',
    'en': 'True or fake? 60 seconds',
    'fr': 'Vrai ou intox ? 60 secondes',
    'it': 'Vero o bufala? 60 secondi',
    'de': 'Wahr oder falsch? 60 Sekunden',
  });
  String get modeBorders => _x({
    'es': 'Fronteras',
    'en': 'Borders',
    'fr': 'Frontières',
    'it': 'Confini',
    'de': 'Grenzen',
  });
  String get modeBordersSub => _x({
    'es': '¿Quién limita con quién?',
    'en': 'Who borders whom?',
    'fr': 'Qui touche qui ?',
    'it': 'Chi confina con chi?',
    'de': 'Wer grenzt an wen?',
  });
  String get modePassport => _x({
    'es': 'Pasaporte',
    'en': 'Passport',
    'fr': 'Passeport',
    'it': 'Passaporto',
    'de': 'Reisepass',
  });
  String get modePassportSub => _x({
    'es': 'Monedas e idiomas del mundo',
    'en': 'Currencies and languages of the world',
    'fr': 'Monnaies et langues du monde',
    'it': 'Monete e lingue del mondo',
    'de': 'Währungen und Sprachen der Welt',
  });
  String get modeCensus => _x({
    'es': 'Censo',
    'en': 'Census',
    'fr': 'Recensement',
    'it': 'Censimento',
    'de': 'Zensus',
  });
  String get modeCensusSub => _x({
    'es': 'Ordena los países por habitantes',
    'en': 'Sort countries by population',
    'fr': 'Classe les pays par habitants',
    'it': 'Ordina i paesi per abitanti',
    'de': 'Sortiere Länder nach Einwohnern',
  });
  String get modeAtlas => _x({
    'es': 'Atlas',
    'en': 'Atlas',
    'fr': 'Atlas',
    'it': 'Atlante',
    'de': 'Atlas',
  });
  String get modeAtlasSub => _x({
    'es': 'Escribe todos los países que sepas',
    'en': 'Type every country you know',
    'fr': 'Écris tous les pays que tu connais',
    'it': 'Scrivi tutti i paesi che conosci',
    'de': 'Schreib alle Länder, die du kennst',
  });
  String get modeSilhouettes => _x({
    'es': 'Siluetas',
    'en': 'Silhouettes',
    'fr': 'Silhouettes',
    'it': 'Sagome',
    'de': 'Umrisse',
  });
  String get modeSilhouettesSub => _x({
    'es': 'Adivina el país por su forma',
    'en': 'Guess the country by its shape',
    'fr': 'Devine le pays à sa forme',
    'it': 'Indovina il paese dalla forma',
    'de': 'Errate das Land an seiner Form',
  });
  String get logbook => _x({
    'es': 'Cuaderno de bitácora',
    'en': 'Logbook',
    'fr': 'Journal de bord',
    'it': 'Diario di bordo',
    'de': 'Logbuch',
  });
  String logbookSub(int n) => _x({
    'es': 'Ficha de los $n países: capital, población, moneda, idioma, fronteras…',
    'en': 'Profiles of all $n countries: capital, population, currency, language, borders…',
    'fr': 'Fiches des $n pays : capitale, population, monnaie, langue, frontières…',
    'it': 'Schede dei $n paesi: capitale, popolazione, moneta, lingua, confini…',
    'de': 'Steckbriefe aller $n Länder: Hauptstadt, Einwohner, Währung, Sprache, Grenzen…',
  });
  String get whatToExplore => _x({
    'es': '¿Qué exploramos hoy?',
    'en': 'What shall we explore today?',
    'fr': 'Qu\'explorons-nous aujourd\'hui ?',
    'it': 'Cosa esploriamo oggi?',
    'de': 'Was erkunden wir heute?',
  });
  String expeditionDiaryOf(String name) => _x({
    'es': 'Diario de expedición de $name',
    'en': '$name\'s expedition diary',
    'fr': 'Journal d\'expédition de $name',
    'it': 'Diario di spedizione di $name',
    'de': 'Expeditionstagebuch von $name',
  });
  String starsCount(int n) => _x({
    'es': '$n estrellas',
    'en': '$n stars',
    'fr': '$n étoiles',
    'it': '$n stelle',
    'de': '$n Sterne',
  });
  String bestStreakN(int n) => _x({
    'es': 'Mejor racha $n',
    'en': 'Best streak $n',
    'fr': 'Meilleure série $n',
    'it': 'Serie migliore $n',
    'de': 'Beste Serie $n',
  });
  String get sectionQuestions => _x({
    'es': 'Preguntas',
    'en': 'Quizzes',
    'fr': 'Questions',
    'it': 'Domande',
    'de': 'Fragen',
  });
  String get sectionMapsData => _x({
    'es': 'Mapas y datos',
    'en': 'Maps and data',
    'fr': 'Cartes et données',
    'it': 'Mappe e dati',
    'de': 'Karten und Daten',
  });
  String get sectionLibrary => _x({
    'es': 'Biblioteca',
    'en': 'Library',
    'fr': 'Bibliothèque',
    'it': 'Biblioteca',
    'de': 'Bibliothek',
  });
  String get sectionBaseCamp => _x({
    'es': 'Campamento base',
    'en': 'Base camp',
    'fr': 'Camp de base',
    'it': 'Campo base',
    'de': 'Basislager',
  });
  String get dailyNewBadge => _x({
    'es': 'NUEVO',
    'en': 'NEW',
    'fr': 'NOUVEAU',
    'it': 'NUOVO',
    'de': 'NEU',
  });
  String dailyTodayScore(int n) => _x({
    'es': 'Hoy: $n puntos · ver ranking',
    'en': 'Today: $n points · see ranking',
    'fr': 'Aujourd\'hui : $n points · voir le classement',
    'it': 'Oggi: $n punti · vedi classifica',
    'de': 'Heute: $n Punkte · Rangliste ansehen',
  });
  String get dailyCardSub => _x({
    'es': '10 preguntas iguales para todos',
    'en': '10 questions, the same for everyone',
    'fr': '10 questions, les mêmes pour tous',
    'it': '10 domande, uguali per tutti',
    'de': '10 Fragen, für alle gleich',
  });
  String get yourCollections => _x({
    'es': 'Tus colecciones',
    'en': 'Your collections',
    'fr': 'Tes collections',
    'it': 'Le tue collezioni',
    'de': 'Deine Sammlungen',
  });
  String get magnifierTip => _x({
    'es': 'Consejo: si te atascas, usa una lupa 🔍 para colocar una pieza automáticamente. Puedes comprarlas en la tienda.',
    'en': 'Tip: if you get stuck, use a magnifier 🔍 to place a piece automatically. You can buy them in the shop.',
    'fr': 'Astuce : si tu bloques, utilise une loupe 🔍 pour placer une pièce automatiquement. Tu peux en acheter dans la boutique.',
    'it': 'Consiglio: se ti blocchi, usa una lente 🔍 per piazzare un pezzo automaticamente. Puoi comprarle nel negozio.',
    'de': 'Tipp: Wenn du feststeckst, setzt eine Lupe 🔍 ein Teil automatisch. Du kannst sie im Shop kaufen.',
  });
  String continueLevel(int level) => _x({
    'es': 'Continuar · Nivel $level',
    'en': 'Continue · Level $level',
    'fr': 'Continuer · Niveau $level',
    'it': 'Continua · Livello $level',
    'de': 'Weiter · Level $level',
  });
  String get levelsWord => _x({
    'es': 'niveles',
    'en': 'levels',
    'fr': 'niveaux',
    'it': 'livelli',
    'de': 'Level',
  });
  String get starsWord => _x({
    'es': 'estrellas',
    'en': 'stars',
    'fr': 'étoiles',
    'it': 'stelle',
    'de': 'Sterne',
  });
  String get catAnimals => _x({
    'es': 'Animales',
    'en': 'Animals',
    'fr': 'Animaux',
    'it': 'Animali',
    'de': 'Tiere',
  });
  String get catAnimalsSub => _x({
    'es': 'Animales salvajes',
    'en': 'Wild animals',
    'fr': 'Animaux sauvages',
    'it': 'Animali selvatici',
    'de': 'Wilde Tiere',
  });
  String get catGallery => _x({
    'es': 'Mi Galería',
    'en': 'My Gallery',
    'fr': 'Ma Galerie',
    'it': 'La mia Galleria',
    'de': 'Meine Galerie',
  });
  String get catGallerySub => _x({
    'es': 'Usa tus propias fotos',
    'en': 'Use your own photos',
    'fr': 'Utilise tes propres photos',
    'it': 'Usa le tue foto',
    'de': 'Nutze deine eigenen Fotos',
  });
  String get accountSection => _x({
    'es': 'Cuenta',
    'en': 'Account',
    'fr': 'Compte',
    'it': 'Account',
    'de': 'Konto',
  });
  String get editProfileSub => _x({
    'es': 'Cambia tu nombre y mira tus estadísticas',
    'en': 'Change your name and see your stats',
    'fr': 'Change ton nom et consulte tes statistiques',
    'it': 'Cambia il tuo nome e guarda le statistiche',
    'de': 'Ändere deinen Namen und sieh deine Statistiken',
  });
  String get aboutSection => _x({
    'es': 'Acerca de',
    'en': 'About',
    'fr': 'À propos',
    'it': 'Informazioni',
    'de': 'Über',
  });
  String get aboutVersion => _x({
    'es': 'Versión 1.0.0 · Aprende geografía jugando',
    'en': 'Version 1.0.0 · Learn geography by playing',
    'fr': 'Version 1.0.0 · Apprends la géographie en jouant',
    'it': 'Versione 1.0.0 · Impara la geografia giocando',
    'de': 'Version 1.0.0 · Geografie spielend lernen',
  });
  String get shopSub => _x({
    'es': 'Equípate para la expedición',
    'en': 'Gear up for the expedition',
    'fr': 'Équipe-toi pour l\'expédition',
    'it': 'Equipaggiati per la spedizione',
    'de': 'Rüste dich für die Expedition',
  });
  String get yourBackpack => _x({
    'es': 'TU MOCHILA',
    'en': 'YOUR BACKPACK',
    'fr': 'TON SAC À DOS',
    'it': 'IL TUO ZAINO',
    'de': 'DEIN RUCKSACK',
  });
  String get profileSub => _x({
    'es': 'Tu pasaporte de explorador',
    'en': 'Your explorer passport',
    'fr': 'Ton passeport d\'explorateur',
    'it': 'Il tuo passaporto da esploratore',
    'de': 'Dein Entdeckerpass',
  });
  String get yourStats => _x({
    'es': 'Tus estadísticas',
    'en': 'Your stats',
    'fr': 'Tes statistiques',
    'it': 'Le tue statistiche',
    'de': 'Deine Statistiken',
  });
  String get statPuzzleStars => _x({
    'es': 'Estrellas puzzle',
    'en': 'Puzzle stars',
    'fr': 'Étoiles puzzle',
    'it': 'Stelle puzzle',
    'de': 'Puzzle-Sterne',
  });
  String get statMagnifiers => _x({
    'es': 'Lupas',
    'en': 'Magnifiers',
    'fr': 'Loupes',
    'it': 'Lenti',
    'de': 'Lupen',
  });
  String get statDailyStreak => _x({
    'es': 'Racha diaria',
    'en': 'Daily streak',
    'fr': 'Série quotidienne',
    'it': 'Serie giornaliera',
    'de': 'Tagesserie',
  });
  String get statBestDaily => _x({
    'es': 'Mejor reto',
    'en': 'Best challenge',
    'fr': 'Meilleur défi',
    'it': 'Sfida migliore',
    'de': 'Beste Aufgabe',
  });
  String get statAtlasWorld => _x({
    'es': 'Atlas mundial',
    'en': 'World atlas',
    'fr': 'Atlas mondial',
    'it': 'Atlante mondiale',
    'de': 'Weltatlas',
  });
  String get recordsNote => _x({
    'es': 'Cada récord es tu mejor partida en ese modo.',
    'en': 'Each record is your best game in that mode.',
    'fr': 'Chaque record est ta meilleure partie dans ce mode.',
    'it': 'Ogni record è la tua partita migliore in quella modalità.',
    'de': 'Jeder Rekord ist dein bestes Spiel in diesem Modus.',
  });
  String get rankingsSub => _x({
    'es': 'Los mejores exploradores',
    'en': 'The best explorers',
    'fr': 'Les meilleurs explorateurs',
    'it': 'I migliori esploratori',
    'de': 'Die besten Entdecker',
  });
  String rankClassification(String unit) => _x({
    'es': 'Clasificación · $unit',
    'en': 'Leaderboard · $unit',
    'fr': 'Classement · $unit',
    'it': 'Classifica · $unit',
    'de': 'Rangliste · $unit',
  });
  String get tabDailyToday => _x({
    'es': 'Reto de hoy',
    'en': 'Today\'s challenge',
    'fr': 'Défi du jour',
    'it': 'Sfida di oggi',
    'de': 'Heutige Aufgabe',
  });
  String get unitPoints => _x({
    'es': 'puntos',
    'en': 'points',
    'fr': 'points',
    'it': 'punti',
    'de': 'Punkte',
  });
  String get unitStreak => _x({
    'es': 'racha',
    'en': 'streak',
    'fr': 'série',
    'it': 'serie',
    'de': 'Serie',
  });
  String get unitCountries => _x({
    'es': 'países',
    'en': 'countries',
    'fr': 'pays',
    'it': 'paesi',
    'de': 'Länder',
  });
  String get friendsSub => _x({
    'es': 'Tu equipo de exploradores',
    'en': 'Your team of explorers',
    'fr': 'Ton équipe d\'explorateurs',
    'it': 'La tua squadra di esploratori',
    'de': 'Dein Entdeckerteam',
  });
  String pendingRequests(int n) => _x({
    'es': '$n solicitudes pendientes',
    'en': '$n pending requests',
    'fr': '$n demandes en attente',
    'it': '$n richieste in sospeso',
    'de': '$n offene Anfragen',
  });
  String get pendingRequest1 => _x({
    'es': '1 solicitud pendiente',
    'en': '1 pending request',
    'fr': '1 demande en attente',
    'it': '1 richiesta in sospeso',
    'de': '1 offene Anfrage',
  });
  String get rejectTip => _x({
    'es': 'Rechazar',
    'en': 'Reject',
    'fr': 'Refuser',
    'it': 'Rifiuta',
    'de': 'Ablehnen',
  });
  String get acceptTip => _x({
    'es': 'Aceptar',
    'en': 'Accept',
    'fr': 'Accepter',
    'it': 'Accetta',
    'de': 'Annehmen',
  });
  String get populationWord => _x({
    'es': 'Población',
    'en': 'Population',
    'fr': 'Population',
    'it': 'Popolazione',
    'de': 'Bevölkerung',
  });
  String get tagNoTime => _x({
    'es': 'Sin tiempo',
    'en': 'No timer',
    'fr': 'Sans chrono',
    'it': 'Senza tempo',
    'de': 'Ohne Zeit',
  });
  String get tagAllCountries => _x({
    'es': 'Todos los países',
    'en': 'All countries',
    'fr': 'Tous les pays',
    'it': 'Tutti i paesi',
    'de': 'Alle Länder',
  });
  String get tagFreeHints => _x({
    'es': 'Pistas gratis',
    'en': 'Free hints',
    'fr': 'Indices gratuits',
    'it': 'Indizi gratis',
    'de': 'Gratis-Tipps',
  });
  String get tag10s => _x({
    'es': '10 s por pregunta',
    'en': '10 s per question',
    'fr': '10 s par question',
    'it': '10 s per domanda',
    'de': '10 s pro Frage',
  });
  String get tagOneMistake => _x({
    'es': 'Un fallo y fuera',
    'en': 'One mistake and out',
    'fr': 'Une erreur et c\'est fini',
    'it': 'Un errore e sei fuori',
    'de': 'Ein Fehler und raus',
  });
  String tagBeat(int n) => _x({
    'es': 'Supera $n',
    'en': 'Beat $n',
    'fr': 'Bats $n',
    'it': 'Supera $n',
    'de': 'Schlage $n',
  });
  String dailyChallengeOf(String date) => _x({
    'es': 'Reto del $date',
    'en': 'Challenge of $date',
    'fr': 'Défi du $date',
    'it': 'Sfida del $date',
    'de': 'Aufgabe vom $date',
  });
  String get dailySameForAll => _x({
    'es': 'Las mismas 10 preguntas para todos los jugadores.',
    'en': 'The same 10 questions for every player.',
    'fr': 'Les mêmes 10 questions pour tous les joueurs.',
    'it': 'Le stesse 10 domande per tutti i giocatori.',
    'de': 'Dieselben 10 Fragen für alle Spieler.',
  });
  String get dailyRule1 => _x({
    'es': '10 preguntas variadas: banderas, capitales, población, monedas e idiomas',
    'en': '10 mixed questions: flags, capitals, population, currencies and languages',
    'fr': '10 questions variées : drapeaux, capitales, population, monnaies et langues',
    'it': '10 domande varie: bandiere, capitali, popolazione, monete e lingue',
    'de': '10 gemischte Fragen: Flaggen, Hauptstädte, Bevölkerung, Währungen und Sprachen',
  });
  String get dailyRule2 => _x({
    'es': '15 segundos por pregunta',
    'en': '15 seconds per question',
    'fr': '15 secondes par question',
    'it': '15 secondi per domanda',
    'de': '15 Sekunden pro Frage',
  });
  String get dailyRule3 => _x({
    'es': '100 puntos por acierto + bonus por rapidez',
    'en': '100 points per correct answer + speed bonus',
    'fr': '100 points par bonne réponse + bonus de rapidité',
    'it': '100 punti per risposta giusta + bonus velocità',
    'de': '100 Punkte pro richtige Antwort + Tempobonus',
  });
  String get dailyRule4 => _x({
    'es': '1 moneda por cada acierto',
    'en': '1 coin per correct answer',
    'fr': '1 pièce par bonne réponse',
    'it': '1 moneta per ogni risposta giusta',
    'de': '1 Münze pro richtige Antwort',
  });
  String get dailyRule5 => _x({
    'es': 'Solo una partida al día',
    'en': 'Only one game per day',
    'fr': 'Une seule partie par jour',
    'it': 'Solo una partita al giorno',
    'de': 'Nur ein Spiel pro Tag',
  });
  String get dailyStartBtn => _x({
    'es': 'Empezar el reto',
    'en': 'Start the challenge',
    'fr': 'Commencer le défi',
    'it': 'Inizia la sfida',
    'de': 'Aufgabe starten',
  });
  String daysN(int n) => _x({
    'es': '$n días',
    'en': '$n days',
    'fr': '$n jours',
    'it': '$n giorni',
    'de': '$n Tage',
  });
  String get day1 => _x({
    'es': '1 día',
    'en': '1 day',
    'fr': '1 jour',
    'it': '1 giorno',
    'de': '1 Tag',
  });
  String dailyKeepStreak(String days) => _x({
    'es': 'Llevas $days seguidos. ¡No rompas la racha!',
    'en': 'You\'re on $days in a row. Don\'t break the streak!',
    'fr': 'Tu en es à $days d\'affilée. Ne casse pas la série !',
    'it': 'Sei a $days di fila. Non interrompere la serie!',
    'de': 'Du bist bei $days in Folge. Reiß die Serie nicht ab!',
  });
  String questionOf(int i, int total) => _x({
    'es': 'Pregunta $i/$total',
    'en': 'Question $i/$total',
    'fr': 'Question $i/$total',
    'it': 'Domanda $i/$total',
    'de': 'Frage $i/$total',
  });
  String get dailyLeaveTitle => _x({
    'es': '¿Abandonar el reto?',
    'en': 'Leave the challenge?',
    'fr': 'Abandonner le défi ?',
    'it': 'Abbandonare la sfida?',
    'de': 'Aufgabe verlassen?',
  });
  String get dailyLeaveBody => _x({
    'es': 'Solo puedes jugar una vez al día. Si sales ahora, se guardará la puntuación que llevas.',
    'en': 'You can only play once a day. If you leave now, your current score will be saved.',
    'fr': 'Tu ne peux jouer qu\'une fois par jour. Si tu quittes maintenant, ton score actuel sera enregistré.',
    'it': 'Puoi giocare solo una volta al giorno. Se esci ora, verrà salvato il punteggio attuale.',
    'de': 'Du kannst nur einmal am Tag spielen. Wenn du jetzt gehst, wird dein aktueller Punktestand gespeichert.',
  });
  String get keepPlaying => _x({
    'es': 'Seguir jugando',
    'en': 'Keep playing',
    'fr': 'Continuer',
    'it': 'Continua a giocare',
    'de': 'Weiterspielen',
  });
  String get dailyDone => _x({
    'es': 'Reto de hoy completado',
    'en': 'Today\'s challenge completed',
    'fr': 'Défi du jour terminé',
    'it': 'Sfida di oggi completata',
    'de': 'Heutige Aufgabe erledigt',
  });
  String pointsAndCorrect(int c) => _x({
    'es': 'puntos · $c/10 aciertos',
    'en': 'points · $c/10 correct',
    'fr': 'points · $c/10 bonnes réponses',
    'it': 'punti · $c/10 corrette',
    'de': 'Punkte · $c/10 richtig',
  });
  String streakN(int n) => _x({
    'es': 'Racha $n',
    'en': 'Streak $n',
    'fr': 'Série $n',
    'it': 'Serie $n',
    'de': 'Serie $n',
  });
  String bestN(int n) => _x({
    'es': 'Mejor $n',
    'en': 'Best $n',
    'fr': 'Meilleur $n',
    'it': 'Migliore $n',
    'de': 'Bestwert $n',
  });
  String nextChallengeIn(int h, int m) => _x({
    'es': 'Nuevo reto en $h h $m min',
    'en': 'New challenge in $h h $m min',
    'fr': 'Nouveau défi dans $h h $m min',
    'it': 'Nuova sfida tra $h h $m min',
    'de': 'Neue Aufgabe in $h Std. $m Min.',
  });
  String get todayRanking => _x({
    'es': 'Ranking de hoy',
    'en': 'Today\'s ranking',
    'fr': 'Classement du jour',
    'it': 'Classifica di oggi',
    'de': 'Heutige Rangliste',
  });
  String get nobodyToday => _x({
    'es': 'Todavía no ha jugado nadie hoy.',
    'en': 'Nobody has played today yet.',
    'fr': 'Personne n\'a encore joué aujourd\'hui.',
    'it': 'Oggi non ha ancora giocato nessuno.',
    'de': 'Heute hat noch niemand gespielt.',
  });
  String get flagsRecognized => _x({
    'es': 'banderas reconocidas',
    'en': 'flags recognised',
    'fr': 'drapeaux reconnus',
    'it': 'bandiere riconosciute',
    'de': 'Flaggen erkannt',
  });
  String get flagRecognized => _x({
    'es': 'bandera reconocida',
    'en': 'flag recognised',
    'fr': 'drapeau reconnu',
    'it': 'bandiera riconosciuta',
    'de': 'Flagge erkannt',
  });
  String get fakeHunterIntroTitle => _x({
    'es': '¿Verdad o bulo?',
    'en': 'True or fake?',
    'fr': 'Vrai ou intox ?',
    'it': 'Vero o bufala?',
    'de': 'Wahr oder falsch?',
  });
  String get fakeHunterIntro => _x({
    'es': 'Tienes 60 segundos. Te iremos dando frases sobre capitales, banderas, población, continentes, monedas e idiomas: descubre cuáles son bulos.\n\nCada fallo te quita 3 segundos.',
    'en': 'You have 60 seconds. We\'ll show you statements about capitals, flags, population, continents, currencies and languages: spot the fakes.\n\nEach mistake costs you 3 seconds.',
    'fr': 'Tu as 60 secondes. Tu verras des phrases sur les capitales, drapeaux, populations, continents, monnaies et langues : repère les intox.\n\nChaque erreur te coûte 3 secondes.',
    'it': 'Hai 60 secondi. Ti mostreremo frasi su capitali, bandiere, popolazione, continenti, monete e lingue: scopri le bufale.\n\nOgni errore ti toglie 3 secondi.',
    'de': 'Du hast 60 Sekunden. Wir zeigen dir Aussagen über Hauptstädte, Flaggen, Bevölkerung, Kontinente, Währungen und Sprachen: Finde die Falschen.\n\nJeder Fehler kostet dich 3 Sekunden.',
  });
  String get falseBtn => _x({
    'es': 'FALSO',
    'en': 'FALSE',
    'fr': 'FAUX',
    'it': 'FALSO',
    'de': 'FALSCH',
  });
  String get trueBtn => _x({
    'es': 'VERDADERO',
    'en': 'TRUE',
    'fr': 'VRAI',
    'it': 'VERO',
    'de': 'WAHR',
  });
  String get fakeHunterResult => _x({
    'es': 'bulos y verdades detectados',
    'en': 'facts and fakes spotted',
    'fr': 'vérités et intox repérées',
    'it': 'verità e bufale scoperte',
    'de': 'Fakten und Fakes erkannt',
  });
  String get censusInstructions => _x({
    'es': 'Ordena de MÁS a MENOS habitantes.\nArrastra los países para moverlos.',
    'en': 'Sort from MOST to FEWEST inhabitants.\nDrag the countries to move them.',
    'fr': 'Classe du PLUS au MOINS d\'habitants.\nFais glisser les pays pour les déplacer.',
    'it': 'Ordina dal PIÙ al MENO popoloso.\nTrascina i paesi per spostarli.',
    'de': 'Sortiere von den MEISTEN zu den WENIGSTEN Einwohnern.\nZiehe die Länder, um sie zu verschieben.',
  });
  String nCountries(int n) => _x({
    'es': '$n países',
    'en': '$n countries',
    'fr': '$n pays',
    'it': '$n paesi',
    'de': '$n Länder',
  });
  String get moreInhabitants => _x({
    'es': 'Más habitantes',
    'en': 'More inhabitants',
    'fr': 'Plus d\'habitants',
    'it': 'Più abitanti',
    'de': 'Mehr Einwohner',
  });
  String get fewerInhabitants => _x({
    'es': 'Menos habitantes',
    'en': 'Fewer inhabitants',
    'fr': 'Moins d\'habitants',
    'it': 'Meno abitanti',
    'de': 'Weniger Einwohner',
  });
  String get checkBtn => _x({
    'es': 'Comprobar',
    'en': 'Check',
    'fr': 'Vérifier',
    'it': 'Verifica',
    'de': 'Prüfen',
  });
  String get perfectNextRound => _x({
    'es': '¡Perfecto! Siguiente ronda',
    'en': 'Perfect! Next round',
    'fr': 'Parfait ! Manche suivante',
    'it': 'Perfetto! Round successivo',
    'de': 'Perfekt! Nächste Runde',
  });
  String get seeResult => _x({
    'es': 'Ver resultado',
    'en': 'See result',
    'fr': 'Voir le résultat',
    'it': 'Vedi risultato',
    'de': 'Ergebnis ansehen',
  });
  String get correctOrderWas => _x({
    'es': 'El orden correcto era:',
    'en': 'The correct order was:',
    'fr': 'L\'ordre correct était :',
    'it': 'L\'ordine corretto era:',
    'de': 'Die richtige Reihenfolge war:',
  });
  String get perfectRound => _x({
    'es': 'ronda perfecta',
    'en': 'perfect round',
    'fr': 'manche parfaite',
    'it': 'round perfetto',
    'de': 'perfekte Runde',
  });
  String get perfectRounds => _x({
    'es': 'rondas perfectas',
    'en': 'perfect rounds',
    'fr': 'manches parfaites',
    'it': 'round perfetti',
    'de': 'perfekte Runden',
  });
  String get silhouettesRecognized => _x({
    'es': 'siluetas reconocidas',
    'en': 'shapes recognised',
    'fr': 'silhouettes reconnues',
    'it': 'sagome riconosciute',
    'de': 'Umrisse erkannt',
  });
  String get atlasHowTo => _x({
    'es': 'Escribe nombres de países: en cuanto aciertes uno, se añade solo. Da igual mayúsculas o tildes.',
    'en': 'Type country names: as soon as you get one right, it\'s added automatically. Capitals and accents don\'t matter.',
    'fr': 'Écris des noms de pays : dès que tu en trouves un, il s\'ajoute tout seul. Majuscules et accents n\'ont pas d\'importance.',
    'it': 'Scrivi nomi di paesi: appena ne indovini uno, si aggiunge da solo. Maiuscole e accenti non contano.',
    'de': 'Schreib Ländernamen: Sobald einer stimmt, wird er automatisch hinzugefügt. Groß-/Kleinschreibung und Akzente sind egal.',
  });
  String get atlasNote => _x({
    'es': 'Puedes escribirlos en español o en tu idioma.',
    'en': 'You can type them in English or Spanish.',
    'fr': 'Tu peux les écrire en français ou en espagnol.',
    'it': 'Puoi scriverli in italiano o in spagnolo.',
    'de': 'Du kannst sie auf Deutsch oder Spanisch schreiben.',
  });
  String get chooseRegion => _x({
    'es': 'Elige una región',
    'en': 'Choose a region',
    'fr': 'Choisis une région',
    'it': 'Scegli una regione',
    'de': 'Wähle eine Region',
  });
  String regionInfo(int total, int mins) => _x({
    'es': '$total países · $mins min',
    'en': '$total countries · $mins min',
    'fr': '$total pays · $mins min',
    'it': '$total paesi · $mins min',
    'de': '$total Länder · $mins Min.',
  });
  String get giveUp => _x({
    'es': 'Rendirse',
    'en': 'Give up',
    'fr': 'Abandonner',
    'it': 'Arrenditi',
    'de': 'Aufgeben',
  });
  String get typeCountry => _x({
    'es': 'Escribe un país…',
    'en': 'Type a country…',
    'fr': 'Écris un pays…',
    'it': 'Scrivi un paese…',
    'de': 'Schreib ein Land…',
  });
  String get missingInRed => _x({
    'es': 'En rojo, los que te faltaron. Pulsa ← para volver.',
    'en': 'In red, the ones you missed. Press ← to go back.',
    'fr': 'En rouge, ceux qui te manquaient. Appuie sur ← pour revenir.',
    'it': 'In rosso, quelli che ti sono mancati. Premi ← per tornare.',
    'de': 'In Rot die, die dir fehlten. Drücke ← zum Zurückgehen.',
  });
  String regionComplete(String region) => _x({
    'es': '¡$region completo!',
    'en': '$region complete!',
    'fr': '$region complet !',
    'it': '$region completato!',
    'de': '$region komplett!',
  });
  String percentOfCountries(int p) => _x({
    'es': '$p % de los países',
    'en': '$p % of the countries',
    'fr': '$p % des pays',
    'it': '$p % dei paesi',
    'de': '$p % der Länder',
  });
  String get worldAll => _x({
    'es': 'Todo el mundo',
    'en': 'Whole world',
    'fr': 'Le monde entier',
    'it': 'Tutto il mondo',
    'de': 'Ganze Welt',
  });
  String countriesOfWorld(int n) => _x({
    'es': '$n países del mundo',
    'en': '$n countries of the world',
    'fr': '$n pays du monde',
    'it': '$n paesi del mondo',
    'de': '$n Länder der Welt',
  });
  String get searchCountryHint => _x({
    'es': 'Busca un país o una capital…',
    'en': 'Search for a country or capital…',
    'fr': 'Cherche un pays ou une capitale…',
    'it': 'Cerca un paese o una capitale…',
    'de': 'Suche ein Land oder eine Hauptstadt…',
  });
  String get filterAll => _x({
    'es': 'Todos',
    'en': 'All',
    'fr': 'Tous',
    'it': 'Tutti',
    'de': 'Alle',
  });
  String noCountriesWith(String q) => _x({
    'es': 'No hay países con «$q»',
    'en': 'No countries match "$q"',
    'fr': 'Aucun pays avec « $q »',
    'it': 'Nessun paese con «$q»',
    'de': 'Keine Länder mit „$q“',
  });
  String pageOf(int i, int total) => _x({
    'es': '$i de $total · desliza para ver más',
    'en': '$i of $total · swipe for more',
    'fr': '$i sur $total · glisse pour voir plus',
    'it': '$i di $total · scorri per vederne altri',
    'de': '$i von $total · wische für mehr',
  });
  String get factCapital => _x({
    'es': 'Capital',
    'en': 'Capital',
    'fr': 'Capitale',
    'it': 'Capitale',
    'de': 'Hauptstadt',
  });
  String get factContinent => _x({
    'es': 'Continente',
    'en': 'Continent',
    'fr': 'Continent',
    'it': 'Continente',
    'de': 'Kontinent',
  });
  String get factPopulation => _x({
    'es': 'Población',
    'en': 'Population',
    'fr': 'Population',
    'it': 'Popolazione',
    'de': 'Einwohner',
  });
  String get factWorldRank => _x({
    'es': 'Puesto mundial',
    'en': 'World rank',
    'fr': 'Rang mondial',
    'it': 'Posizione mondiale',
    'de': 'Weltrang',
  });
  String rankInhabitants(int n) => _x({
    'es': '#$n en habitantes',
    'en': '#$n by population',
    'fr': '#$n en nombre d\'habitants',
    'it': '#$n per abitanti',
    'de': '#$n nach Einwohnern',
  });
  String get factCurrency => _x({
    'es': 'Moneda',
    'en': 'Currency',
    'fr': 'Monnaie',
    'it': 'Moneta',
    'de': 'Währung',
  });
  String get factLanguage => _x({
    'es': 'Idioma principal',
    'en': 'Main language',
    'fr': 'Langue principale',
    'it': 'Lingua principale',
    'de': 'Hauptsprache',
  });
  String get factCoast => _x({
    'es': 'Costa',
    'en': 'Coast',
    'fr': 'Côte',
    'it': 'Costa',
    'de': 'Küste',
  });
  String get hasCoastYes => _x({
    'es': 'Tiene salida al mar',
    'en': 'Has access to the sea',
    'fr': 'A un accès à la mer',
    'it': 'Ha sbocco sul mare',
    'de': 'Hat Meerzugang',
  });
  String get hasCoastNo => _x({
    'es': 'Sin salida al mar',
    'en': 'Landlocked',
    'fr': 'Sans accès à la mer',
    'it': 'Senza sbocco sul mare',
    'de': 'Binnenstaat',
  });
  String get factLocation => _x({
    'es': 'Situación',
    'en': 'Location',
    'fr': 'Situation',
    'it': 'Posizione',
    'de': 'Lage',
  });
  String get factNeighbors => _x({
    'es': 'Países vecinos',
    'en': 'Neighbouring countries',
    'fr': 'Pays voisins',
    'it': 'Paesi confinanti',
    'de': 'Nachbarländer',
  });
  String get noLandNeighbors => _x({
    'es': 'Ninguno por tierra',
    'en': 'None by land',
    'fr': 'Aucun par la terre',
    'it': 'Nessuno via terra',
    'de': 'Keine auf dem Landweg',
  });
  String get sectionProfile => _x({
    'es': 'Ficha',
    'en': 'Profile',
    'fr': 'Fiche',
    'it': 'Scheda',
    'de': 'Steckbrief',
  });
  String get sectionFlagColors => _x({
    'es': 'Colores de la bandera',
    'en': 'Flag colours',
    'fr': 'Couleurs du drapeau',
    'it': 'Colori della bandiera',
    'de': 'Flaggenfarben',
  });
  String get sectionBordersTap => _x({
    'es': 'Fronteras · toca para ver',
    'en': 'Borders · tap to view',
    'fr': 'Frontières · touche pour voir',
    'it': 'Confini · tocca per vedere',
    'de': 'Grenzen · tippen zum Ansehen',
  });
  String get dataInSpanish => _x({
    'es': 'Capitales, monedas e idiomas se muestran en español.',
    'en': 'Capitals, currencies and languages are shown in Spanish.',
    'fr': 'Capitales, monnaies et langues sont affichées en espagnol.',
    'it': 'Capitali, monete e lingue sono mostrate in spagnolo.',
    'de': 'Hauptstädte, Währungen und Sprachen werden auf Spanisch angezeigt.',
  });
  String levelOf(int n, int total) => _x({
    'es': 'Nivel $n de $total',
    'en': 'Level $n of $total',
    'fr': 'Niveau $n sur $total',
    'it': 'Livello $n di $total',
    'de': 'Level $n von $total',
  });
  String get mapCompleted => _x({
    'es': '¡Mapa completado!',
    'en': 'Map completed!',
    'fr': 'Carte terminée !',
    'it': 'Mappa completata!',
    'de': 'Karte abgeschlossen!',
  });
  String get progressWord => _x({
    'es': 'Progreso',
    'en': 'Progress',
    'fr': 'Progression',
    'it': 'Progresso',
    'de': 'Fortschritt',
  });
  String levelsProgress(int d, int total) => _x({
    'es': '$d/$total niveles',
    'en': '$d/$total levels',
    'fr': '$d/$total niveaux',
    'it': '$d/$total livelli',
    'de': '$d/$total Level',
  });
  String regionLevels(int r, int a, int b) => _x({
    'es': 'REGIÓN $r · NIVELES $a–$b',
    'en': 'REGION $r · LEVELS $a–$b',
    'fr': 'RÉGION $r · NIVEAUX $a–$b',
    'it': 'REGIONE $r · LIVELLI $a–$b',
    'de': 'REGION $r · LEVEL $a–$b',
  });
  String playLevel(int n) => _x({
    'es': 'Jugar nivel $n',
    'en': 'Play level $n',
    'fr': 'Jouer niveau $n',
    'it': 'Gioca livello $n',
    'de': 'Level $n spielen',
  });
  String replayLevel(int n) => _x({
    'es': 'Repetir nivel $n',
    'en': 'Replay level $n',
    'fr': 'Rejouer niveau $n',
    'it': 'Rigioca livello $n',
    'de': 'Level $n wiederholen',
  });
  String get playHere => _x({
    'es': '¡JUEGA AQUÍ!',
    'en': 'PLAY HERE!',
    'fr': 'JOUE ICI !',
    'it': 'GIOCA QUI!',
    'de': 'HIER SPIELEN!',
  });
  String levelN(int n) => _x({
    'es': 'Nivel $n',
    'en': 'Level $n',
    'fr': 'Niveau $n',
    'it': 'Livello $n',
    'de': 'Level $n',
  });
  String piecesInfo(int r, int c, int n) => _x({
    'es': '$r×$c · $n piezas',
    'en': '$r×$c · $n pieces',
    'fr': '$r×$c · $n pièces',
    'it': '$r×$c · $n pezzi',
    'de': '$r×$c · $n Teile',
  });
  String get mayTakeSeconds => _x({
    'es': 'Puede tardar unos segundos',
    'en': 'This may take a few seconds',
    'fr': 'Cela peut prendre quelques secondes',
    'it': 'Potrebbe richiedere qualche secondo',
    'de': 'Das kann ein paar Sekunden dauern',
  });
  String get retryBtn => _x({
    'es': 'Reintentar',
    'en': 'Retry',
    'fr': 'Réessayer',
    'it': 'Riprova',
    'de': 'Erneut versuchen',
  });
  String get pickFromGallery => _x({
    'es': 'Elegir foto de la galería',
    'en': 'Pick a photo from the gallery',
    'fr': 'Choisir une photo de la galerie',
    'it': 'Scegli una foto dalla galleria',
    'de': 'Foto aus der Galerie wählen',
  });
  String get loadImageBtn => _x({
    'es': 'Cargar imagen',
    'en': 'Load image',
    'fr': 'Charger l\'image',
    'it': 'Carica immagine',
    'de': 'Bild laden',
  });
  String movesN(int n) => _x({
    'es': 'Movimientos: $n',
    'en': 'Moves: $n',
    'fr': 'Coups : $n',
    'it': 'Mosse: $n',
    'de': 'Züge: $n',
  });
  String get completeBang => _x({
    'es': '✅ ¡Completo!',
    'en': '✅ Complete!',
    'fr': '✅ Terminé !',
    'it': '✅ Completato!',
    'de': '✅ Fertig!',
  });
  String placedLeft(int p, int t, int l) => _x({
    'es': '$p/$t · quedan $l',
    'en': '$p/$t · $l left',
    'fr': '$p/$t · reste $l',
    'it': '$p/$t · ne restano $l',
    'de': '$p/$t · noch $l',
  });
  String inQueue(int n) => _x({
    'es': 'Quedan $n en cola',
    'en': '$n left in the queue',
    'fr': '$n en attente',
    'it': '$n in coda',
    'de': 'Noch $n in der Warteschlange',
  });
  String get tapToTake => _x({
    'es': '👆 Pulsa para coger',
    'en': '👆 Tap to take',
    'fr': '👆 Touche pour prendre',
    'it': '👆 Tocca per prendere',
    'de': '👆 Tippe zum Nehmen',
  });
  String nextPieceLeft(int n) => _x({
    'es': 'la siguiente pieza  ($n restantes)',
    'en': 'the next piece  ($n left)',
    'fr': 'la pièce suivante  ($n restantes)',
    'it': 'il pezzo successivo  ($n rimasti)',
    'de': 'das nächste Teil  ($n übrig)',
  });
  String get tapPieceToMove => _x({
    'es': 'Toca una pieza del tablero\npara moverla',
    'en': 'Tap a piece on the board\nto move it',
    'fr': 'Touche une pièce du plateau\npour la déplacer',
    'it': 'Tocca un pezzo del tabellone\nper spostarlo',
    'de': 'Tippe auf ein Teil auf dem Brett,\num es zu verschieben',
  });
  String get nextWord => _x({
    'es': 'Siguiente',
    'en': 'Next',
    'fr': 'Suivant',
    'it': 'Successivo',
    'de': 'Nächstes',
  });
  String get levelCompletedTitle => _x({
    'es': '¡NIVEL COMPLETADO!',
    'en': 'LEVEL COMPLETE!',
    'fr': 'NIVEAU TERMINÉ !',
    'it': 'LIVELLO COMPLETATO!',
    'de': 'LEVEL GESCHAFFT!',
  });
  String get rewardsTitle => _x({
    'es': 'RECOMPENSAS',
    'en': 'REWARDS',
    'fr': 'RÉCOMPENSES',
    'it': 'RICOMPENSE',
    'de': 'BELOHNUNGEN',
  });
  String magnifiersN(int n) => _x({
    'es': '+$n lupas',
    'en': '+$n magnifiers',
    'fr': '+$n loupes',
    'it': '+$n lenti',
    'de': '+$n Lupen',
  });
  String get magnifier1 => _x({
    'es': '+1 lupa',
    'en': '+1 magnifier',
    'fr': '+1 loupe',
    'it': '+1 lente',
    'de': '+1 Lupe',
  });
  String get boardWord => _x({
    'es': 'Tablero',
    'en': 'Board',
    'fr': 'Plateau',
    'it': 'Tabellone',
    'de': 'Brett',
  });
  String get movesShort => _x({
    'es': 'Movs.',
    'en': 'Moves',
    'fr': 'Coups',
    'it': 'Mosse',
    'de': 'Züge',
  });
  String get difficultyWord => _x({
    'es': 'Dificultad',
    'en': 'Difficulty',
    'fr': 'Difficulté',
    'it': 'Difficoltà',
    'de': 'Schwierigkeit',
  });
  String get mapBtn => _x({
    'es': 'Mapa',
    'en': 'Map',
    'fr': 'Carte',
    'it': 'Mappa',
    'de': 'Karte',
  });
  String get improveBtn => _x({
    'es': 'Mejorar',
    'en': 'Improve',
    'fr': 'Améliorer',
    'it': 'Migliora',
    'de': 'Verbessern',
  });
  String nextLevelN(int n) => _x({
    'es': 'Siguiente nivel ($n)',
    'en': 'Next level ($n)',
    'fr': 'Niveau suivant ($n)',
    'it': 'Livello successivo ($n)',
    'de': 'Nächstes Level ($n)',
  });
  String get restartBtn => _x({
    'es': 'Reiniciar',
    'en': 'Restart',
    'fr': 'Recommencer',
    'it': 'Ricomincia',
    'de': 'Neustart',
  });
  String get restartTitle => _x({
    'es': '¿Reiniciar el nivel?',
    'en': 'Restart the level?',
    'fr': 'Recommencer le niveau ?',
    'it': 'Ricominciare il livello?',
    'de': 'Level neu starten?',
  });
  String restartBody(int p, int m) => _x({
    'es': 'Se quitarán las $p piezas colocadas y los $m movimientos. Las piezas se volverán a mezclar.',
    'en': 'The $p placed pieces and $m moves will be cleared. The pieces will be shuffled again.',
    'fr': 'Les $p pièces placées et les $m coups seront effacés. Les pièces seront remélangées.',
    'it': 'Verranno rimossi i $p pezzi piazzati e le $m mosse. I pezzi verranno rimescolati.',
    'de': 'Die $p gelegten Teile und $m Züge werden gelöscht. Die Teile werden neu gemischt.',
  });
  String get levelRestarted => _x({
    'es': '🔄 Nivel reiniciado',
    'en': '🔄 Level restarted',
    'fr': '🔄 Niveau recommencé',
    'it': '🔄 Livello ricominciato',
    'de': '🔄 Level neu gestartet',
  });
  String get usingWikiPhoto => _x({
    'es': 'Usando foto de Wikipedia.',
    'en': 'Using a Wikipedia photo.',
    'fr': 'Photo Wikipédia utilisée.',
    'it': 'Uso una foto di Wikipedia.',
    'de': 'Wikipedia-Foto wird verwendet.',
  });
  String imageLoadError(int n) => _x({
    'es': 'No se pudo cargar la imagen del nivel $n.',
    'en': 'Could not load the image for level $n.',
    'fr': 'Impossible de charger l\'image du niveau $n.',
    'it': 'Impossibile caricare l\'immagine del livello $n.',
    'de': 'Das Bild für Level $n konnte nicht geladen werden.',
  });
  String get invalidImage => _x({
    'es': 'La imagen no es un JPG/PNG válido o está dañada',
    'en': 'The image is not a valid JPG/PNG or is damaged',
    'fr': 'L\'image n\'est pas un JPG/PNG valide ou est endommagée',
    'it': 'L\'immagine non è un JPG/PNG valido o è danneggiata',
    'de': 'Das Bild ist kein gültiges JPG/PNG oder beschädigt',
  });
  String get starsDone => _x({
    'es': 'Completado',
    'en': 'Completed',
    'fr': 'Terminé',
    'it': 'Completato',
    'de': 'Geschafft',
  });
  String get guessPopulation => _x({
    'es': 'Adivina la población',
    'en': 'Guess the population',
    'fr': 'Devine la population',
    'it': 'Indovina la popolazione',
    'de': 'Errate die Einwohnerzahl',
  });
  String get whichMore => _x({
    'es': '¿Cuál tiene MÁS habitantes?',
    'en': 'Which has MORE inhabitants?',
    'fr': 'Lequel a le PLUS d\'habitants ?',
    'it': 'Quale ha PIÙ abitanti?',
    'de': 'Welches hat MEHR Einwohner?',
  });
  String get whichFewer => _x({
    'es': '¿Cuál tiene MENOS habitantes?',
    'en': 'Which has FEWER inhabitants?',
    'fr': 'Lequel a le MOINS d\'habitants ?',
    'it': 'Quale ha MENO abitanti?',
    'de': 'Welches hat WENIGER Einwohner?',
  });
  String get inhabShort => _x({
    'es': 'hab.',
    'en': 'pop.',
    'fr': 'hab.',
    'it': 'ab.',
    'de': 'Einw.',
  });
  String get correctAnswerWas => _x({
    'es': 'La respuesta correcta era:',
    'en': 'The correct answer was:',
    'fr': 'La bonne réponse était :',
    'it': 'La risposta corretta era:',
    'de': 'Die richtige Antwort war:',
  });
  String get streakWord => _x({
    'es': 'Racha',
    'en': 'Streak',
    'fr': 'Série',
    'it': 'Serie',
    'de': 'Serie',
  });
  String get recordWord => _x({
    'es': 'Récord',
    'en': 'Record',
    'fr': 'Record',
    'it': 'Record',
    'de': 'Rekord',
  });
  String get backToMenu => _x({
    'es': 'Volver al menú',
    'en': 'Back to menu',
    'fr': 'Retour au menu',
    'it': 'Torna al menu',
    'de': 'Zurück zum Menü',
  });
  String alreadyTried(String name) => _x({
    'es': 'Ya intentaste $name',
    'en': 'You already tried $name',
    'fr': 'Tu as déjà essayé $name',
    'it': 'Hai già provato $name',
    'de': 'Du hast $name schon versucht',
  });
  String attemptsOf(int n, int max) => _x({
    'es': '$n/$max intentos',
    'en': '$n/$max attempts',
    'fr': '$n/$max essais',
    'it': '$n/$max tentativi',
    'de': '$n/$max Versuche',
  });
  String get newWord => _x({
    'es': 'Nuevo',
    'en': 'New',
    'fr': 'Nouveau',
    'it': 'Nuovo',
    'de': 'Neu',
  });
  String get colContinentShort => _x({
    'es': 'Cont.',
    'en': 'Cont.',
    'fr': 'Cont.',
    'it': 'Cont.',
    'de': 'Kont.',
  });
  String get colPopShort => _x({
    'es': 'Pobla.',
    'en': 'Pop.',
    'fr': 'Pop.',
    'it': 'Pop.',
    'de': 'Einw.',
  });
  String attemptsLeft(int n) => _x({
    'es': '$n intentos restantes',
    'en': '$n attempts left',
    'fr': '$n essais restants',
    'it': '$n tentativi rimasti',
    'de': 'Noch $n Versuche',
  });
  String get attemptLeft1 => _x({
    'es': '1 intento restante',
    'en': '1 attempt left',
    'fr': '1 essai restant',
    'it': '1 tentativo rimasto',
    'de': 'Noch 1 Versuch',
  });
  String solvedIn(int n, int s) => _x({
    'es': 'En $n intentos  •  Racha $s 🔥',
    'en': 'In $n attempts  •  Streak $s 🔥',
    'fr': 'En $n essais  •  Série $s 🔥',
    'it': 'In $n tentativi  •  Serie $s 🔥',
    'de': 'In $n Versuchen  •  Serie $s 🔥',
  });
  String solvedIn1(int s) => _x({
    'es': 'En 1 intento  •  Racha $s 🔥',
    'en': 'In 1 attempt  •  Streak $s 🔥',
    'fr': 'En 1 essai  •  Série $s 🔥',
    'it': 'In 1 tentativo  •  Serie $s 🔥',
    'de': 'In 1 Versuch  •  Serie $s 🔥',
  });
  String get itWasThis => _x({
    'es': 'Era este país:',
    'en': 'It was this country:',
    'fr': 'C\'était ce pays :',
    'it': 'Era questo paese:',
    'de': 'Es war dieses Land:',
  });
  String get playAgain => _x({
    'es': 'Jugar de nuevo',
    'en': 'Play again',
    'fr': 'Rejouer',
    'it': 'Gioca ancora',
    'de': 'Nochmal spielen',
  });
  String get playerDefault => _x({
    'es': 'Jugador',
    'en': 'Player',
    'fr': 'Joueur',
    'it': 'Giocatore',
    'de': 'Spieler',
  });
  String get countryCol => _x({
    'es': 'PAÍS',
    'en': 'COUNTRY',
    'fr': 'PAYS',
    'it': 'PAESE',
    'de': 'LAND',
  });
  String get yesWord => _x({
    'es': 'Sí',
    'en': 'Yes',
    'fr': 'Oui',
    'it': 'Sì',
    'de': 'Ja',
  });
  String get noWord => _x({
    'es': 'No',
    'en': 'No',
    'fr': 'Non',
    'it': 'No',
    'de': 'Nein',
  });
  String get latNorth => _x({
    'es': 'Norte',
    'en': 'North',
    'fr': 'Nord',
    'it': 'Nord',
    'de': 'Nord',
  });
  String get latCenter => _x({
    'es': 'Centro',
    'en': 'Centre',
    'fr': 'Centre',
    'it': 'Centro',
    'de': 'Mitte',
  });
  String get latSouth => _x({
    'es': 'Sur',
    'en': 'South',
    'fr': 'Sud',
    'it': 'Sud',
    'de': 'Süd',
  });
  String get newRecordBang => _x({
    'es': '¡NUEVO RÉCORD!',
    'en': 'NEW RECORD!',
    'fr': 'NOUVEAU RECORD !',
    'it': 'NUOVO RECORD!',
    'de': 'NEUER REKORD!',
  });
  String get gameOverBang => _x({
    'es': '¡GAME OVER!',
    'en': 'GAME OVER!',
    'fr': 'PARTIE TERMINÉE !',
    'it': 'GAME OVER!',
    'de': 'SPIEL VORBEI!',
  });

  // ── Funciones con lógica ────────────────────────────────────────────────────

  /// Frases aleatorias del resumen de partida.
  List<String> get randomPhrases => [phrase1, phrase2, phrase3, phrase4];

  /// Nombre de continente (los datos están en español).
  String continentName(String es) {
    const t = {
      'Europa':  {'en': 'Europe', 'fr': 'Europe', 'it': 'Europa', 'de': 'Europa'},
      'Asia':    {'en': 'Asia', 'fr': 'Asie', 'it': 'Asia', 'de': 'Asien'},
      'África':  {'en': 'Africa', 'fr': 'Afrique', 'it': 'Africa', 'de': 'Afrika'},
      'América': {'en': 'America', 'fr': 'Amérique', 'it': 'America', 'de': 'Amerika'},
      'Oceanía': {'en': 'Oceania', 'fr': 'Océanie', 'it': 'Oceania', 'de': 'Ozeanien'},
      'Todo el mundo': {'en': 'Whole world', 'fr': 'Le monde entier',
                        'it': 'Tutto il mondo', 'de': 'Ganze Welt'},
    };
    return t[es]?[languageCode] ?? es;
  }

  /// "Norte", "Centro", "Sur" + continente → "Sur de Europa" / "Southern Europe"…
  String positionLabel(String lat, String continent) {
    final c = continentName(continent);
    const en = {'Norte': 'Northern', 'Centro': 'Central', 'Sur': 'Southern'};
    const fr = {'Norte': 'du Nord', 'Centro': 'centrale', 'Sur': 'du Sud'};
    const it = {'Norte': 'settentrionale', 'Centro': 'centrale',
                'Sur': 'meridionale'};
    const de = {'Norte': 'Nord', 'Centro': 'Zentral', 'Sur': 'Süd'};
    switch (languageCode) {
      case 'en': return '${en[lat] ?? lat} $c';
      case 'fr': return '$c ${fr[lat] ?? lat}';
      case 'it': return '$c ${it[lat] ?? lat}';
      case 'de': return '${de[lat] ?? lat}-$c';
      default:   return '$lat de $continent';
    }
  }

  /// Colores de bandera del Cuaderno (los datos están en español).
  String flagColorName(String es) {
    const t = {
      'Rojo':     {'en': 'Red', 'fr': 'Rouge', 'it': 'Rosso', 'de': 'Rot'},
      'Amarillo': {'en': 'Yellow', 'fr': 'Jaune', 'it': 'Giallo', 'de': 'Gelb'},
      'Verde':    {'en': 'Green', 'fr': 'Vert', 'it': 'Verde', 'de': 'Grün'},
      'Blanco':   {'en': 'White', 'fr': 'Blanc', 'it': 'Bianco', 'de': 'Weiß'},
      'Azul':     {'en': 'Blue', 'fr': 'Bleu', 'it': 'Blu', 'de': 'Blau'},
      'Negro':    {'en': 'Black', 'fr': 'Noir', 'it': 'Nero', 'de': 'Schwarz'},
      'Naranja':  {'en': 'Orange', 'fr': 'Orange', 'it': 'Arancione', 'de': 'Orange'},
      'Granate':  {'en': 'Maroon', 'fr': 'Bordeaux', 'it': 'Granata', 'de': 'Weinrot'},
    };
    if (languageCode == 'es') return es;
    return t[es]?[languageCode] ?? colorName(es);
  }

  /// Fecha corta: "3 de diciembre" / "December 3" / "3 décembre"…
  String dayMonth(DateTime d) {
    const months = {
      'es': ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
             'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'],
      'en': ['January', 'February', 'March', 'April', 'May', 'June', 'July',
             'August', 'September', 'October', 'November', 'December'],
      'fr': ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet',
             'août', 'septembre', 'octobre', 'novembre', 'décembre'],
      'it': ['gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
             'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'],
      'de': ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli',
             'August', 'September', 'Oktober', 'November', 'Dezember'],
    };
    final m = (months[languageCode] ?? months['es']!)[d.month - 1];
    switch (languageCode) {
      case 'en': return '$m ${d.day}';
      case 'de': return '${d.day}. $m';
      case 'es': return '${d.day} de $m';
      default:   return '${d.day} $m';
    }
  }

  /// Población en miles → "47,4 millones" / "47.4 million"…
  String populationText(int k) {
    final dec = languageCode == 'en' ? '.' : ',';
    String fmt(double v, int digits) =>
        v.toStringAsFixed(digits).replaceAll('.', dec);
    if (k >= 1000000) {
      final v = fmt(k / 1000000, 2);
      return _x({'es': '$v mil millones', 'en': '$v billion',
          'fr': '$v milliards', 'it': '$v miliardi', 'de': '$v Mrd.'});
    }
    if (k >= 1000) {
      final m = k / 1000;
      final v = fmt(m, m >= 100 ? 0 : 1);
      return _x({'es': '$v millones', 'en': '$v million',
          'fr': '$v millions', 'it': '$v milioni', 'de': '$v Mio.'});
    }
    return _x({'es': '$k mil', 'en': '${k}k', 'fr': '$k mille',
        'it': '$k mila', 'de': '$k Tsd.'});
  }

  /// "1 día" / "3 días"…
  String daysCount(int n) => n == 1 ? day1 : daysN(n);

  /// "1 solicitud pendiente" / "3 solicitudes pendientes"…
  String pendingCount(int n) => n == 1 ? pendingRequest1 : pendingRequests(n);

  String magnifiersWon(int n) => n == 1 ? magnifier1 : magnifiersN(n);

  String attemptsLeftText(int n) => n == 1 ? attemptLeft1 : attemptsLeft(n);

  String solvedInText(int n, int streak) =>
      n == 1 ? solvedIn1(streak) : solvedIn(n, streak);

  /// Dificultad del puzzle según el nivel (igual que PuzzleEngine).
  String difficultyName(int level) {
    if (level <= 20) return diffEasy;
    if (level <= 40) return diffNormal;
    if (level <= 60) return diffMedium;
    if (level <= 80) return diffHard;
    return diffExpert;
  }

  /// Texto según las estrellas conseguidas (igual que PuzzleEngine).
  String starsLabel(int stars) {
    switch (stars) {
      case 5:  return starsPerfect;
      case 4:  return starsExcellent;
      case 3:  return starsGood;
      default: return starsDone;
    }
  }


  /// Nombre del animal de cada nivel de puzzle.
  String animalName(String es) {
    const t = {
      'León': ['Lion', 'Lion', 'Leone', 'Löwe'],
      'Tigre': ['Tiger', 'Tigre', 'Tigre', 'Tiger'],
      'Leopardo': ['Leopard', 'Léopard', 'Leopardo', 'Leopard'],
      'Elefante': ['Elephant', 'Éléphant', 'Elefante', 'Elefant'],
      'Jirafa': ['Giraffe', 'Girafe', 'Giraffa', 'Giraffe'],
      'Cebra': ['Zebra', 'Zèbre', 'Zebra', 'Zebra'],
      'Rinoceronte': ['Rhinoceros', 'Rhinocéros', 'Rinoceronte', 'Nashorn'],
      'Hipopótamo': ['Hippopotamus', 'Hippopotame', 'Ippopotamo', 'Flusspferd'],
      'Guepardo': ['Cheetah', 'Guépard', 'Ghepardo', 'Gepard'],
      'Jaguar': ['Jaguar', 'Jaguar', 'Giaguaro', 'Jaguar'],
      'Oso Panda': ['Giant Panda', 'Panda géant', 'Panda gigante', 'Großer Panda'],
      'Oso Polar': ['Polar Bear', 'Ours polaire', 'Orso polare', 'Eisbär'],
      'Gorila': ['Gorilla', 'Gorille', 'Gorilla', 'Gorilla'],
      'Chimpancé': ['Chimpanzee', 'Chimpanzé', 'Scimpanzé', 'Schimpanse'],
      'Orangután': ['Orangutan', 'Orang-outan', 'Orango', 'Orang-Utan'],
      'Koala': ['Koala', 'Koala', 'Koala', 'Koala'],
      'Canguro': ['Kangaroo', 'Kangourou', 'Canguro', 'Känguru'],
      'Lobo': ['Wolf', 'Loup', 'Lupo', 'Wolf'],
      'Zorro': ['Fox', 'Renard', 'Volpe', 'Fuchs'],
      'Lince': ['Lynx', 'Lynx', 'Lince', 'Luchs'],
      'Águila': ['Eagle', 'Aigle', 'Aquila', 'Adler'],
      'Búho': ['Owl', 'Hibou', 'Gufo', 'Eule'],
      'Flamenco': ['Flamingo', 'Flamant rose', 'Fenicottero', 'Flamingo'],
      'Tucán': ['Toucan', 'Toucan', 'Tucano', 'Tukan'],
      'Loro': ['Parrot', 'Perroquet', 'Pappagallo', 'Papagei'],
      'Pingüino': ['Penguin', 'Manchot', 'Pinguino', 'Pinguin'],
      'Pavo Real': ['Peacock', 'Paon', 'Pavone', 'Pfau'],
      'Colibrí': ['Hummingbird', 'Colibri', 'Colibrì', 'Kolibri'],
      'Pelícano': ['Pelican', 'Pélican', 'Pellicano', 'Pelikan'],
      'Cigüeña': ['Stork', 'Cigogne', 'Cicogna', 'Storch'],
      'Ballena Azul': ['Blue Whale', 'Baleine bleue', 'Balenottera azzurra', 'Blauwal'],
      'Delfín': ['Dolphin', 'Dauphin', 'Delfino', 'Delfin'],
      'Tiburón Blanco': ['Great White Shark', 'Grand requin blanc', 'Squalo bianco', 'Weißer Hai'],
      'Pulpo': ['Octopus', 'Pieuvre', 'Polpo', 'Krake'],
      'Tortuga Marina': ['Sea Turtle', 'Tortue marine', 'Tartaruga marina', 'Meeresschildkröte'],
      'Foca': ['Seal', 'Phoque', 'Foca', 'Robbe'],
      'Orca': ['Orca', 'Orque', 'Orca', 'Orca'],
      'Manta Raya': ['Manta Ray', 'Raie manta', 'Manta', 'Mantarochen'],
      'Cocodrilo': ['Crocodile', 'Crocodile', 'Coccodrillo', 'Krokodil'],
      'Anaconda': ['Anaconda', 'Anaconda', 'Anaconda', 'Anakonda'],
      'Camello': ['Camel', 'Chameau', 'Cammello', 'Kamel'],
      'Bisonte': ['Bison', 'Bison', 'Bisonte', 'Bison'],
      'Reno': ['Reindeer', 'Renne', 'Renna', 'Rentier'],
      'Alce': ['Moose', 'Élan', 'Alce', 'Elch'],
      'Ciervo': ['Deer', 'Cerf', 'Cervo', 'Hirsch'],
      'Mapache': ['Raccoon', 'Raton laveur', 'Procione', 'Waschbär'],
      'Nutria Marina': ['Sea Otter', 'Loutre de mer', 'Lontra marina', 'Seeotter'],
      'Iguana': ['Iguana', 'Iguane', 'Iguana', 'Leguan'],
      'Camaleón': ['Chameleon', 'Caméléon', 'Camaleonte', 'Chamäleon'],
      'Rana': ['Frog', 'Grenouille', 'Rana', 'Frosch'],
      'Mariposa Monarca': ['Monarch Butterfly', 'Monarque', 'Farfalla monarca', 'Monarchfalter'],
      'Libélula': ['Dragonfly', 'Libellule', 'Libellula', 'Libelle'],
      'Abeja': ['Bee', 'Abeille', 'Ape', 'Biene'],
      'Mantis Religiosa': ['Praying Mantis', 'Mante religieuse', 'Mantide religiosa', 'Gottesanbeterin'],
      'Escorpión': ['Scorpion', 'Scorpion', 'Scorpione', 'Skorpion'],
      'Araña': ['Spider', 'Araignée', 'Ragno', 'Spinne'],
      'Cangrejo': ['Crab', 'Crabe', 'Granchio', 'Krabbe'],
      'Langosta': ['Lobster', 'Homard', 'Aragosta', 'Hummer'],
      'Medusa': ['Jellyfish', 'Méduse', 'Medusa', 'Qualle'],
      'Estrella de Mar': ['Starfish', 'Étoile de mer', 'Stella marina', 'Seestern'],
      'Caballo': ['Horse', 'Cheval', 'Cavallo', 'Pferd'],
      'Toro': ['Bull', 'Taureau', 'Toro', 'Stier'],
      'Oveja': ['Sheep', 'Mouton', 'Pecora', 'Schaf'],
      'Cabra': ['Goat', 'Chèvre', 'Capra', 'Ziege'],
      'Llama': ['Llama', 'Lama', 'Lama', 'Lama'],
      'Alpaca': ['Alpaca', 'Alpaga', 'Alpaca', 'Alpaka'],
      'Cóndor': ['Condor', 'Condor', 'Condor', 'Kondor'],
      'Tapir': ['Tapir', 'Tapir', 'Tapiro', 'Tapir'],
      'Armadillo': ['Armadillo', 'Tatou', 'Armadillo', 'Gürteltier'],
      'Perezoso': ['Sloth', 'Paresseux', 'Bradipo', 'Faultier'],
      'Mandril': ['Mandrill', 'Mandrill', 'Mandrillo', 'Mandrill'],
      'Babuino': ['Baboon', 'Babouin', 'Babbuino', 'Pavian'],
      'Lémur': ['Lemur', 'Lémurien', 'Lemure', 'Lemur'],
      'Suricata': ['Meerkat', 'Suricate', 'Suricato', 'Erdmännchen'],
      'Wombat': ['Wombat', 'Wombat', 'Vombato', 'Wombat'],
      'Ornitorrinco': ['Platypus', 'Ornithorynque', 'Ornitorinco', 'Schnabeltier'],
      'Quokka': ['Quokka', 'Quokka', 'Quokka', 'Quokka'],
      'Axolote': ['Axolotl', 'Axolotl', 'Axolotl', 'Axolotl'],
      'Zorro Fennec': ['Fennec Fox', 'Fennec', 'Fennec', 'Wüstenfuchs'],
      'Pangolín': ['Pangolin', 'Pangolin', 'Pangolino', 'Schuppentier'],
      'Narval': ['Narwhal', 'Narval', 'Narvalo', 'Narwal'],
      'Manatí': ['Manatee', 'Lamantin', 'Lamantino', 'Seekuh'],
      'Beluga': ['Beluga', 'Béluga', 'Beluga', 'Beluga'],
      'Cachalote': ['Sperm Whale', 'Cachalot', 'Capodoglio', 'Pottwal'],
      'Pez Payaso': ['Clownfish', 'Poisson-clown', 'Pesce pagliaccio', 'Clownfisch'],
      'Pez Globo': ['Pufferfish', 'Poisson-globe', 'Pesce palla', 'Kugelfisch'],
      'Caballito de Mar': ['Seahorse', 'Hippocampe', 'Cavalluccio marino', 'Seepferdchen'],
      'Calamar': ['Squid', 'Calmar', 'Calamaro', 'Tintenfisch'],
      'Morsa': ['Walrus', 'Morse', 'Tricheco', 'Walross'],
      'Okapi': ['Okapi', 'Okapi', 'Okapi', 'Okapi'],
      'Dragón de Komodo': ['Komodo Dragon', 'Dragon de Komodo', 'Drago di Komodo', 'Komodowaran'],
      'Gecko': ['Gecko', 'Gecko', 'Geco', 'Gecko'],
      'Cobra Real': ['King Cobra', 'Cobra royal', 'Cobra reale', 'Königskobra'],
      'Pitón Reticulada': ['Reticulated Python', 'Python réticulé', 'Pitone reticolato', 'Netzpython'],
      'Dingo': ['Dingo', 'Dingo', 'Dingo', 'Dingo'],
      'Coyote': ['Coyote', 'Coyote', 'Coyote', 'Kojote'],
      'Puma': ['Puma', 'Puma', 'Puma', 'Puma'],
      'Oso Hormiguero': ['Anteater', 'Fourmilier', 'Formichiere', 'Ameisenbär'],
      'Ocelote': ['Ocelot', 'Ocelot', 'Ocelot', 'Ozelot'],
      'Lobo Ártico': ['Arctic Wolf', 'Loup arctique', 'Lupo artico', 'Polarwolf'],
    };
    const idx = {'en': 0, 'fr': 1, 'it': 2, 'de': 3};
    final i = idx[languageCode];
    if (i == null) return es;
    return t[es]?[i] ?? es;
  }

  /// Nombre del país en el idioma de la app. Completa la tabla de
  /// AppLocalizations.countryName con los países que le faltaban.
  String countryL(String es) {
    if (languageCode == 'es') return es;
    const extra = {
      'Antigua y Barbuda': ['Antigua and Barbuda', 'Antigua-et-Barbuda', 'Antigua e Barbuda', 'Antigua und Barbuda'],
      'Bahamas': ['Bahamas', 'Bahamas', 'Bahamas', 'Bahamas'],
      'Bangladesh': ['Bangladesh', 'Bangladesh', 'Bangladesh', 'Bangladesch'],
      'Barbados': ['Barbados', 'Barbade', 'Barbados', 'Barbados'],
      'Belice': ['Belize', 'Belize', 'Belize', 'Belize'],
      'Benín': ['Benin', 'Bénin', 'Benin', 'Benin'],
      'Botsuana': ['Botswana', 'Botswana', 'Botswana', 'Botswana'],
      'Brunéi': ['Brunei', 'Brunei', 'Brunei', 'Brunei'],
      'Burkina Faso': ['Burkina Faso', 'Burkina Faso', 'Burkina Faso', 'Burkina Faso'],
      'Bután': ['Bhutan', 'Bhoutan', 'Bhutan', 'Bhutan'],
      'Cabo Verde': ['Cape Verde', 'Cap-Vert', 'Capo Verde', 'Kap Verde'],
      'Chad': ['Chad', 'Tchad', 'Ciad', 'Tschad'],
      'Comoras': ['Comoros', 'Comores', 'Comore', 'Komoren'],
      'Dominica': ['Dominica', 'Dominique', 'Dominica', 'Dominica'],
      'EE.UU.': ['USA', 'États-Unis', 'Stati Uniti', 'USA'],
      'El Salvador': ['El Salvador', 'Salvador', 'El Salvador', 'El Salvador'],
      'Fiji': ['Fiji', 'Fidji', 'Figi', 'Fidschi'],
      'Fiyi': ['Fiji', 'Fidji', 'Figi', 'Fidschi'],
      'Gabón': ['Gabon', 'Gabon', 'Gabon', 'Gabun'],
      'Gambia': ['Gambia', 'Gambie', 'Gambia', 'Gambia'],
      'Granada': ['Grenada', 'Grenade', 'Grenada', 'Grenada'],
      'Guinea': ['Guinea', 'Guinée', 'Guinea', 'Guinea'],
      'Guinea Ecuatorial': ['Equatorial Guinea', 'Guinée équatoriale', 'Guinea Equatoriale', 'Äquatorialguinea'],
      'Guinea-Bisáu': ['Guinea-Bissau', 'Guinée-Bissau', 'Guinea-Bissau', 'Guinea-Bissau'],
      'Islas Marshall': ['Marshall Islands', 'Îles Marshall', 'Isole Marshall', 'Marshallinseln'],
      'Islas Salomón': ['Solomon Islands', 'Îles Salomon', 'Isole Salomone', 'Salomonen'],
      'Kirguistán': ['Kyrgyzstan', 'Kirghizistan', 'Kirghizistan', 'Kirgisistan'],
      'Kiribati': ['Kiribati', 'Kiribati', 'Kiribati', 'Kiribati'],
      'Laos': ['Laos', 'Laos', 'Laos', 'Laos'],
      'Lesoto': ['Lesotho', 'Lesotho', 'Lesotho', 'Lesotho'],
      'Liberia': ['Liberia', 'Liberia', 'Liberia', 'Liberia'],
      'Liechtenstein': ['Liechtenstein', 'Liechtenstein', 'Liechtenstein', 'Liechtenstein'],
      'Maldivas': ['Maldives', 'Maldives', 'Maldive', 'Malediven'],
      'Mali': ['Mali', 'Mali', 'Mali', 'Mali'],
      'Malí': ['Mali', 'Mali', 'Mali', 'Mali'],
      'Mauricio': ['Mauritius', 'Maurice', 'Mauritius', 'Mauritius'],
      'Mauritania': ['Mauritania', 'Mauritanie', 'Mauritania', 'Mauretanien'],
      'Micronesia': ['Micronesia', 'Micronésie', 'Micronesia', 'Mikronesien'],
      'Mongolia': ['Mongolia', 'Mongolie', 'Mongolia', 'Mongolei'],
      'Nauru': ['Nauru', 'Nauru', 'Nauru', 'Nauru'],
      'Níger': ['Niger', 'Niger', 'Niger', 'Niger'],
      'Palau': ['Palau', 'Palaos', 'Palau', 'Palau'],
      'RD Congo': ['DR Congo', 'RD Congo', 'RD del Congo', 'DR Kongo'],
      'Rep. Checa': ['Czechia', 'Tchéquie', 'Cechia', 'Tschechien'],
      'Rep. Dominicana': ['Dominican Rep.', 'Rép. dominicaine', 'Rep. Dominicana', 'Dominikanische Rep.'],
      'República Centroafricana': ['Central African Republic', 'République centrafricaine', 'Repubblica Centrafricana', 'Zentralafrikanische Republik'],
      'Ruanda': ['Rwanda', 'Rwanda', 'Ruanda', 'Ruanda'],
      'Samoa': ['Samoa', 'Samoa', 'Samoa', 'Samoa'],
      'San Cristóbal y Nieves': ['Saint Kitts and Nevis', 'Saint-Christophe-et-Niévès', 'Saint Kitts e Nevis', 'St. Kitts und Nevis'],
      'San Vicente y las Granadinas': ['Saint Vincent and the Grenadines', 'Saint-Vincent-et-les-Grenadines', 'Saint Vincent e Grenadine', 'St. Vincent und die Grenadinen'],
      'Santa Lucía': ['Saint Lucia', 'Sainte-Lucie', 'Santa Lucia', 'St. Lucia'],
      'Santo Tomé y Príncipe': ['São Tomé and Príncipe', 'Sao Tomé-et-Principe', 'São Tomé e Príncipe', 'São Tomé und Príncipe'],
      'Seychelles': ['Seychelles', 'Seychelles', 'Seychelles', 'Seychellen'],
      'Sierra Leona': ['Sierra Leone', 'Sierra Leone', 'Sierra Leone', 'Sierra Leone'],
      'Suazilandia': ['Eswatini', 'Eswatini', 'eSwatini', 'Eswatini'],
      'Sudán del Sur': ['South Sudan', 'Soudan du Sud', 'Sudan del Sud', 'Südsudan'],
      'Taiwán': ['Taiwan', 'Taïwan', 'Taiwan', 'Taiwan'],
      'Tayikistán': ['Tajikistan', 'Tadjikistan', 'Tagikistan', 'Tadschikistan'],
      'Timor Oriental': ['East Timor', 'Timor oriental', 'Timor Est', 'Osttimor'],
      'Togo': ['Togo', 'Togo', 'Togo', 'Togo'],
      'Tonga': ['Tonga', 'Tonga', 'Tonga', 'Tonga'],
      'Turkmenistán': ['Turkmenistan', 'Turkménistan', 'Turkmenistan', 'Turkmenistan'],
      'Tuvalu': ['Tuvalu', 'Tuvalu', 'Tuvalu', 'Tuvalu'],
      'Vanuatu': ['Vanuatu', 'Vanuatu', 'Vanuatu', 'Vanuatu'],
      'Yibuti': ['Djibouti', 'Djibouti', 'Gibuti', 'Dschibuti'],
    };
    const idx = {'en': 0, 'fr': 1, 'it': 2, 'de': 3};
    final base = countryName(es);
    if (base != es) return base;
    final i = idx[languageCode];
    return i == null ? es : (extra[es]?[i] ?? es);
  }

  /// Regiones del mapa de puzzles.
  String sectionName(String es) {
    const t = {
      'Sabana y Felinos':     ['Savannah & Big Cats', 'Savane et félins', 'Savana e felini', 'Savanne & Großkatzen'],
      'Osos y Primates':      ['Bears & Primates', 'Ours et primates', 'Orsi e primati', 'Bären & Primaten'],
      'Reino de las Aves':    ['Kingdom of Birds', 'Royaume des oiseaux', 'Regno degli uccelli', 'Reich der Vögel'],
      'Océano Profundo':      ['Deep Ocean', 'Océan profond', 'Oceano profondo', 'Tiefsee'],
      'Bosques y Praderas':   ['Forests & Meadows', 'Forêts et prairies', 'Boschi e praterie', 'Wälder & Wiesen'],
      'Bichos Increíbles':    ['Amazing Bugs', 'Bestioles incroyables', 'Insetti incredibili', 'Erstaunliche Krabbler'],
      'Granja y Montaña':     ['Farm & Mountain', 'Ferme et montagne', 'Fattoria e montagna', 'Bauernhof & Berge'],
      'Rarezas del Mundo':    ['World Oddities', 'Curiosités du monde', 'Rarità del mondo', 'Kuriositäten der Welt'],
      'Gigantes Marinos':     ['Sea Giants', 'Géants des mers', 'Giganti marini', 'Meeresriesen'],
      'Reptiles y Cazadores': ['Reptiles & Hunters', 'Reptiles et chasseurs', 'Rettili e cacciatori', 'Reptilien & Jäger'],
      'Primeros Recuerdos':   ['First Memories', 'Premiers souvenirs', 'Primi ricordi', 'Erste Erinnerungen'],
      'Familia':              ['Family', 'Famille', 'Famiglia', 'Familie'],
      'Naturaleza':           ['Nature', 'Nature', 'Natura', 'Natur'],
      'Viajes':               ['Travel', 'Voyages', 'Viaggi', 'Reisen'],
      'Celebraciones':        ['Celebrations', 'Fêtes', 'Feste', 'Feiern'],
      'Ciudad':               ['City', 'Ville', 'Città', 'Stadt'],
      'Mascotas':             ['Pets', 'Animaux de compagnie', 'Animali domestici', 'Haustiere'],
      'Gastronomía':          ['Food', 'Gastronomie', 'Gastronomia', 'Essen'],
      'Arte y Cultura':       ['Art & Culture', 'Art et culture', 'Arte e cultura', 'Kunst & Kultur'],
      'Favoritos':            ['Favourites', 'Favoris', 'Preferiti', 'Favoriten'],
    };
    const idx = {'en': 0, 'fr': 1, 'it': 2, 'de': 3};
    final i = idx[languageCode];
    if (i == null) return es;
    return t[es]?[i] ?? es;
  }
}