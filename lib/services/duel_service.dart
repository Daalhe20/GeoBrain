import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/world_data.dart';
import '../screens/trivia_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  DuelService — toda la lógica de duelos en Firestore
// ─────────────────────────────────────────────────────────────────────────────
class DuelService {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get myUid => _auth.currentUser!.uid;

  // ── Enviar desafío ─────────────────────────────────────────────────────────
  Future<String> challengeFriend({
    required String friendUid,
    required String friendName,
    required TriviaMode mode,
  }) async {
    final myDoc = await _db.collection('users').doc(myUid).get();
    final myName = (myDoc.data()?['username'] as String?) ?? 'Tú';

    final ref = _db.collection('duels').doc();
    await ref.set({
      'duelId':          ref.id,
      'challenger':      myUid,
      'challenged':      friendUid,
      'challengerName':  myName,
      'challengedName':  friendName,
      'mode':            mode == TriviaMode.flags ? 'flags' : 'capitals',
      'status':          'pending',
      'createdAt':       FieldValue.serverTimestamp(),
      // Se rellenan al aceptar
      'questions':       [],
      'currentQuestion': 0,
      'questionStartedAt': null,
      'challengerAnswered': false,
      'challengedAnswered': false,
      'challengerAnswer':  null,
      'challengedAnswer':  null,
      'challengerScore':   0,
      'challengedScore':   0,
      'challengerStreak':  0,
      'challengedStreak':  0,
    });
    return ref.id;
  }

  // ── Aceptar desafío ────────────────────────────────────────────────────────
  Future<void> acceptDuel(String duelId) async {
    final questions = _generateQuestions();
    await _db.collection('duels').doc(duelId).update({
      'status':            'active',
      'questions':         questions,
      'currentQuestion':   0,
      'questionStartedAt': FieldValue.serverTimestamp(),
      'challengerAnswered': false,
      'challengedAnswered': false,
      'challengerAnswer':  null,
      'challengedAnswer':  null,
    });
  }

  // ── Rechazar / cancelar desafío ────────────────────────────────────────────
  Future<void> declineDuel(String duelId) async {
    await _db.collection('duels').doc(duelId).update({'status': 'cancelled'});
  }

  // ── Enviar respuesta ───────────────────────────────────────────────────────
  /// [answerIdx] = 0-3, o -1 si timeout
  Future<void> submitAnswer(String duelId, int answerIdx, bool isChallenger) async {
    final field = isChallenger ? 'challengerAnswer' : 'challengedAnswer';
    final doneField = isChallenger ? 'challengerAnswered' : 'challengedAnswered';
    await _db.collection('duels').doc(duelId).update({
      field:     answerIdx,
      doneField: true,
    });
  }

  // ── Avanzar pregunta (llamado cuando ambos respondieron) ───────────────────
  /// Calcula puntos, actualiza streaks y avanza o termina el duelo.
  /// Solo lo ejecuta el challenger para evitar doble escritura.
  Future<void> advanceQuestion(String duelId, Map<String, dynamic> data) async {
    final currentQ    = (data['currentQuestion'] as int?) ?? 0;
    final questions   = List<Map<String, dynamic>>.from(
        (data['questions'] as List).map((e) => Map<String, dynamic>.from(e as Map)));

    if (currentQ >= questions.length) return;

    final q           = questions[currentQ];
    final correctOpt  = (q['correctOpt'] as int?) ?? 0;

    final cAnswer  = (data['challengerAnswer'] as int?) ?? -1;
    final dAnswer  = (data['challengedAnswer'] as int?) ?? -1;
    final cCorrect = cAnswer == correctOpt;
    final dCorrect = dAnswer == correctOpt;

    // Streaks
    int cStreak = (data['challengerStreak'] as int?) ?? 0;
    int dStreak = (data['challengedStreak'] as int?) ?? 0;
    cStreak = cCorrect ? cStreak + 1 : 0;
    dStreak = dCorrect ? dStreak + 1 : 0;

    // Puntos (multiplicador por racha)
    int cPts = cCorrect ? _streakBonus(cStreak) : 0;
    int dPts = dCorrect ? _streakBonus(dStreak) : 0;

    final newCScore = ((data['challengerScore'] as int?) ?? 0) + cPts;
    final newDScore = ((data['challengedScore'] as int?) ?? 0) + dPts;

    final nextQ = currentQ + 1;
    final isLast = nextQ >= questions.length;

    await _db.collection('duels').doc(duelId).update({
      'challengerScore':   newCScore,
      'challengedScore':   newDScore,
      'challengerStreak':  cStreak,
      'challengedStreak':  dStreak,
      'currentQuestion':   nextQ,
      'status':            isLast ? 'finished' : 'active',
      'challengerAnswered': false,
      'challengedAnswered': false,
      'challengerAnswer':  null,
      'challengedAnswer':  null,
      'questionStartedAt': isLast ? null : FieldValue.serverTimestamp(),
    });
  }

  // ── Streams ────────────────────────────────────────────────────────────────
  Stream<QuerySnapshot> pendingDuelsStream() =>
      _db.collection('duels')
          .where('challenged', isEqualTo: myUid)
          .snapshots();

  Stream<DocumentSnapshot> duelStream(String duelId) =>
      _db.collection('duels').doc(duelId).snapshots();

  // ── Helpers ────────────────────────────────────────────────────────────────
  static int _streakBonus(int streak) {
    if (streak >= 10) return 3;
    if (streak >= 5)  return 2;
    return 1;
  }

  /// Versión pública para usar en la UI
  static int streakBonusPublic(int streak) => _streakBonus(streak);

  static List<Map<String, dynamic>> _generateQuestions() {
    final rng  = Random();
    final deck = List.generate(WorldData.length, (i) => i)..shuffle(rng);
    return List.generate(30, (i) {
      final correct = deck[i % deck.length];
      final wrong = List.generate(WorldData.length, (j) => j)
        ..remove(correct)
        ..shuffle(rng);
      final opts = [correct, wrong[0], wrong[1], wrong[2]]..shuffle(rng);
      return {
        'countryIdx': correct,
        'options':    opts,
        'correctOpt': opts.indexOf(correct),
      };
    });
  }
}