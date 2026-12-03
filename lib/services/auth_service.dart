import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game_category.dart';
import '../screens/trivia_screen.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<User?> register(String email, String password, String username) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user?.updateDisplayName(username);
    await _db.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'username': username,
      'email': email,
      for (final cat in GameCategory.values) ..._defaultCategoryData(cat),
      'friends': [],
      'friendRequestsSent': [],
      'friendRequestsReceived': [],
      'xp': 0,
      'playerLevel': 1,
      'coins': 0,
      'magnifiers': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return cred.user;
  }

  static Map<String, dynamic> _defaultCategoryData(GameCategory cat) => {
    cat.levelKey:  1,
    cat.starsKey:  <String, int>{},
    cat.totalKey:  0,
  };

  Future<User?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    return cred.user;
  }

  Future<void> logout() async => _auth.signOut();

  Future<void> resetPassword(String email) async =>
      _auth.sendPasswordResetEmail(email: email);

  // ── Progreso por categoría ─────────────────────────────────────────────────

  Future<int> getUserLevel(
      {GameCategory category = GameCategory.gallery}) async {
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    return (doc.data()?[category.levelKey] as int?) ?? 1;
  }

  Future<Map<int, int>> getLevelStars(
      {GameCategory category = GameCategory.gallery}) async {
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    final raw =
        doc.data()?[category.starsKey] as Map<String, dynamic>? ?? {};
    return raw.map((k, v) => MapEntry(int.parse(k), (v as int?) ?? 0));
  }

  // ── Tablas de recompensa ───────────────────────────────────────────────────
  static const _xpTable    = [0, 10, 20, 35, 55, 80];
  static const _coinsTable = [0,  0,  0,  1,  2,  5];

  static RewardResult calcReward(int prevStars, int newStars) {
    if (newStars <= prevStars) return const RewardResult(xp: 0, coins: 0);
    int xp = 0, coins = 0;
    for (int s = prevStars + 1; s <= newStars; s++) {
      xp    += _xpTable[s];
      coins += _coinsTable[s];
    }
    return RewardResult(xp: xp, coins: coins);
  }

  static int xpForLevel(int level) =>
      level <= 1 ? 0 : 100 + (level - 2) * 100;

  Future<RewardResult> completeLevel(int level, int stars,
      {GameCategory category = GameCategory.gallery}) async {
    final ref  = _db.collection('users').doc(currentUser!.uid);
    final doc  = await ref.get();
    final data = doc.data() ?? {};

    final currentPuzzleLevel = (data[category.levelKey] as int?) ?? 1;
    final levelStars = Map<String, dynamic>.from(
        (data[category.starsKey] as Map<String, dynamic>?) ?? {});

    final prevStars = (levelStars['$level'] as int?) ?? 0;
    final reward    = calcReward(prevStars, stars);

    if (stars > prevStars) levelStars['$level'] = stars;

    final totalStars = levelStars.values
        .fold<int>(0, (s, v) => s + ((v as int?) ?? 0));

    final oldXp    = (data['xp']          as int?) ?? 0;
    final oldPlvl  = (data['playerLevel']  as int?) ?? 1;
    final oldCoins = (data['coins']        as int?) ?? 0;
    final newXp    = oldXp + reward.xp;
    final newCoins = oldCoins + reward.coins;

    int newPlvl = oldPlvl;
    int xpLeft  = newXp;
    while (xpLeft >= xpForLevel(newPlvl + 1)) {
      xpLeft -= xpForLevel(newPlvl + 1);
      newPlvl++;
    }

    final lupasGained   = newPlvl - oldPlvl;
    final oldMagnifiers = (data['magnifiers'] as int?) ?? 0;

    final updates = <String, dynamic>{
      category.starsKey: levelStars,
      category.totalKey: totalStars,
      'xp':          newXp,
      'playerLevel': newPlvl,
      'coins':       newCoins,
      if (lupasGained > 0) 'magnifiers': oldMagnifiers + lupasGained,
    };

    final isFirstCompletion = prevStars == 0;
    if (level == currentPuzzleLevel && isFirstCompletion && level < 100) {
      updates[category.levelKey] = level + 1;
    }

    await ref.update(updates);

    return reward.copyWith(
      levelUps:       newPlvl - oldPlvl,
      newPlayerLevel: newPlvl,
      newXp:          newXp,
      xpForNext:      xpForLevel(newPlvl + 1),
      xpCurrent:      newXp - _sumXpUpTo(newPlvl),
    );
  }

  int _sumXpUpTo(int level) {
    int total = 0;
    for (int l = 2; l <= level; l++) {
      total += xpForLevel(l);
    }
    return total;
  }

  // ── Migración de campos (usuarios existentes) ──────────────────────────────
  /// Llamar desde HomeScreen.initState() para rellenar campos que falten.
  Future<void> migrateUserFields() async {
    final uid = currentUser?.uid;
    if (uid == null) return;

    final doc     = await _db.collection('users').doc(uid).get();
    final data    = doc.data() ?? {};
    final updates = <String, dynamic>{};

    // Campos originales
    if (!data.containsKey('xp'))          updates['xp']          = 0;
    if (!data.containsKey('playerLevel')) updates['playerLevel'] = 1;
    if (!data.containsKey('coins'))       updates['coins']       = 0;
    if (!data.containsKey('magnifiers'))  updates['magnifiers']  = 0;

    for (final cat in GameCategory.values) {
      if (!data.containsKey(cat.levelKey)) updates[cat.levelKey] = 1;
      if (!data.containsKey(cat.starsKey)) updates[cat.starsKey] = <String, int>{};
      if (!data.containsKey(cat.totalKey)) updates[cat.totalKey] = 0;
    }

    if (updates.isNotEmpty) {
      await _db.collection('users').doc(uid).update(updates);
    }
  }

  // ── Tienda ─────────────────────────────────────────────────────────────────
  static const int magnifierCost = 10;

  Future<bool> buyMagnifier() async {
    final ref   = _db.collection('users').doc(currentUser!.uid);
    final doc   = await ref.get();
    final data  = doc.data() ?? {};
    final coins = (data['coins'] as int?) ?? 0;
    if (coins < magnifierCost) return false;
    await ref.update({
      'coins':      coins - magnifierCost,
      'magnifiers': FieldValue.increment(1),
    });
    return true;
  }

  Future<bool> useMagnifier() async {
    final ref  = _db.collection('users').doc(currentUser!.uid);
    final doc  = await ref.get();
    final data = doc.data() ?? {};
    final mags = (data['magnifiers'] as int?) ?? 0;
    if (mags <= 0) return false;
    await ref.update({'magnifiers': FieldValue.increment(-1)});
    return true;
  }

  // ── Trivia ─────────────────────────────────────────────────────────────────
  static String _triviaKey(TriviaMode mode) =>
      mode == TriviaMode.flags ? 'flagsRecord' : 'capitalsRecord';

  Future<int> getTriviaRecord(TriviaMode mode) async {
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    return (doc.data()?[_triviaKey(mode)] as int?) ?? 0;
  }

  Future<bool> saveTriviaRecord(TriviaMode mode, int streak) async {
    if (streak <= 0) return false;
    final ref  = _db.collection('users').doc(currentUser!.uid);
    final doc  = await ref.get();
    final prev = (doc.data()?[_triviaKey(mode)] as int?) ?? 0;
    if (streak > prev) {
      await ref.update({_triviaKey(mode): streak});
      return true;
    }
    return false;
  }

  // ── Récords genéricos (modos nuevos) ──────────────────────────────────────
  Future<int> getRecord(String key) async {
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    return (doc.data()?[key] as int?) ?? 0;
  }

  /// Guarda [value] si supera el récord. Devuelve true si es nuevo récord.
  Future<bool> saveRecord(String key, int value) async {
    if (value <= 0) return false;
    final ref  = _db.collection('users').doc(currentUser!.uid);
    final doc  = await ref.get();
    final prev = (doc.data()?[key] as int?) ?? 0;
    if (value > prev) {
      await ref.update({key: value});
      return true;
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getRecordRankings(String key) async {
    final snap = await _db
        .collection('users')
        .orderBy(key, descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ── Reto diario ────────────────────────────────────────────────────────────
  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  static String get todayKey => dayKey(DateTime.now());

  /// Semilla del día: todos los jugadores reciben las mismas preguntas.
  static int get todaySeed {
    final n = DateTime.now();
    return n.year * 10000 + n.month * 100 + n.day;
  }

  Future<DailyStatus> getDailyStatus() async {
    final doc  = await _db.collection('users').doc(currentUser!.uid).get();
    final d    = doc.data() ?? {};
    final last = d['dailyLast'] as String?;
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    final streak = (d['dailyStreak'] as int?) ?? 0;
    return DailyStatus(
      playedToday: last == todayKey,
      score:   last == todayKey ? ((d['dailyScore'] as int?) ?? 0) : 0,
      correct: last == todayKey ? ((d['dailyCorrect'] as int?) ?? 0) : 0,
      // La racha sigue viva si jugó hoy o ayer
      streak: (last == todayKey || last == yesterday) ? streak : 0,
      best:   (d['dailyBest'] as int?) ?? 0,
    );
  }

  /// Guarda el resultado de hoy, actualiza la racha y da monedas
  /// (1 por acierto). Si ya se jugó hoy no hace nada.
  Future<DailyStatus> saveDaily(int score, int correct) async {
    final ref  = _db.collection('users').doc(currentUser!.uid);
    final doc  = await ref.get();
    final d    = doc.data() ?? {};
    final last = d['dailyLast'] as String?;
    if (last == todayKey) return getDailyStatus();

    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    final prevStreak = (d['dailyStreak'] as int?) ?? 0;
    final streak = last == yesterday ? prevStreak + 1 : 1;
    final best   = (d['dailyBest'] as int?) ?? 0;

    await ref.update({
      'dailyLast':    todayKey,
      'dailyScore':   score,
      'dailyCorrect': correct,
      'dailyStreak':  streak,
      'dailyBest':    score > best ? score : best,
      'coins':        FieldValue.increment(correct),
    });
    return DailyStatus(playedToday: true, score: score, correct: correct,
        streak: streak, best: score > best ? score : best, coinsEarned: correct);
  }

  /// Ranking del día (sin índices compuestos: filtra y ordena en el cliente).
  Future<List<Map<String, dynamic>>> getDailyRankings() async {
    final snap = await _db
        .collection('users')
        .where('dailyLast', isEqualTo: todayKey)
        .get();
    final list = snap.docs.map((d) => d.data()).toList()
      ..sort((a, b) => ((b['dailyScore'] as int?) ?? 0)
          .compareTo((a['dailyScore'] as int?) ?? 0));
    return list.take(20).toList();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream() =>
      _db.collection('users').doc(currentUser!.uid).snapshots();

  // ── Rankings ───────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getRankings(
      {GameCategory category = GameCategory.gallery}) async {
    final snap = await _db
        .collection('users')
        .orderBy(category.totalKey, descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<Map<String, dynamic>> getUserData() async {
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    return doc.data() ?? {};
  }

  Future<List<Map<String, dynamic>>> getTriviaRankings(TriviaMode mode) async {
    final key  = _triviaKey(mode);
    final snap = await _db
        .collection('users')
        .orderBy(key, descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<List<Map<String, dynamic>>> getWorldleRankings() async {
    final snap = await _db
        .collection('users')
        .orderBy('worldleRecord', descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<List<Map<String, dynamic>>> getWorldMarketRankings() async {
    final snap = await _db
        .collection('users')
        .orderBy('worldMarketRecord', descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<List<Map<String, dynamic>>> getGlobalRankings() async {
    final snap = await _db.collection('users').get();
    final list = snap.docs.map((d) {
      final data  = d.data();
      final total = GameCategory.values.fold<int>(
          0, (s, cat) => s + ((data[cat.totalKey] as int?) ?? 0));
      return {...data, 'globalStars': total};
    }).toList();
    list.sort((a, b) =>
        ((b['globalStars'] as int?) ?? 0)
            .compareTo((a['globalStars'] as int?) ?? 0));
    return list.take(10).toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Claves de récord de los modos nuevos
// ─────────────────────────────────────────────────────────────────────────────
class RecordKeys {
  static const reverseFlags = 'reverseFlagsRecord';
  static const trueFalse    = 'trueFalseRecord';
  static const order        = 'orderRecord';
  static const neighbors    = 'neighborsRecord';
  static const currencyLang = 'currencyLangRecord';
  static const silhouettes  = 'silhouetteRecord';
  /// Nombra los países: un récord por región (europa, asia, mundo…).
  static String nameRegion(String id) => 'name_$id';
}

class DailyStatus {
  final bool playedToday;
  final int score, correct, streak, best, coinsEarned;
  const DailyStatus({
    required this.playedToday, required this.score, required this.correct,
    required this.streak, required this.best, this.coinsEarned = 0,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Modelo de recompensa
// ─────────────────────────────────────────────────────────────────────────────
class RewardResult {
  final int xp;
  final int coins;
  final int levelUps;
  final int newPlayerLevel;
  final int newXp;
  final int xpForNext;
  final int xpCurrent;

  const RewardResult({
    required this.xp,
    required this.coins,
    this.levelUps       = 0,
    this.newPlayerLevel = 1,
    this.newXp          = 0,
    this.xpForNext      = 200,
    this.xpCurrent      = 0,
  });

  RewardResult copyWith({
    int? xp, int? coins, int? levelUps,
    int? newPlayerLevel, int? newXp, int? xpForNext, int? xpCurrent,
  }) => RewardResult(
    xp:             xp             ?? this.xp,
    coins:          coins          ?? this.coins,
    levelUps:       levelUps       ?? this.levelUps,
    newPlayerLevel: newPlayerLevel ?? this.newPlayerLevel,
    newXp:          newXp          ?? this.newXp,
    xpForNext:      xpForNext      ?? this.xpForNext,
    xpCurrent:      xpCurrent      ?? this.xpCurrent,
  );

  bool get hasReward => xp > 0 || coins > 0;
}