import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/world_data.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/app_localizations.dart';
import '../widgets/geo_ui.dart';

// ─────────────────────────────────────────────────────────────────────────────
enum TriviaMode { flags, capitals }
enum TriviaSubMode { campaign, survival }
// ─────────────────────────────────────────────────────────────────────────────

const _kBgDeep = Color(0xFF07101E);
const _kBgCard = Color(0xFF0D1C2E);

const Map<String, List<Color>> _flagColors = {
  '🇪🇸': [Color(0xFFAA151B), Color(0xFFF1BF00)],
  '🇫🇷': [Color(0xFF002395), Color(0xFFFFFFFF), Color(0xFFED2939)],
  '🇩🇪': [Color(0xFF000000), Color(0xFFDD0000), Color(0xFFFFCE00)],
  '🇮🇹': [Color(0xFF009246), Color(0xFFFFFFFF), Color(0xFFCE2B37)],
  '🇵🇹': [Color(0xFF006600), Color(0xFFFF0000)],
  '🇬🇧': [Color(0xFF012169), Color(0xFFFFFFFF), Color(0xFFC8102E)],
  '🇳🇱': [Color(0xFFAE1C28), Color(0xFFFFFFFF), Color(0xFF21468B)],
  '🇧🇪': [Color(0xFF000000), Color(0xFFFFD90C), Color(0xFFEF3340)],
  '🇨🇭': [Color(0xFFFF0000), Color(0xFFFFFFFF)],
  '🇦🇹': [Color(0xFFED2939), Color(0xFFFFFFFF)],
  '🇸🇪': [Color(0xFF006AA7), Color(0xFFFFCD00)],
  '🇳🇴': [Color(0xFFEF2B2D), Color(0xFFFFFFFF), Color(0xFF002868)],
  '🇩🇰': [Color(0xFFC60C30), Color(0xFFFFFFFF)],
  '🇫🇮': [Color(0xFFFFFFFF), Color(0xFF003580)],
  '🇵🇱': [Color(0xFFFFFFFF), Color(0xFFDC143C)],
  '🇨🇿': [Color(0xFFFFFFFF), Color(0xFFD7141A), Color(0xFF11457E)],
  '🇭🇺': [Color(0xFFCE2939), Color(0xFFFFFFFF), Color(0xFF477050)],
  '🇷🇴': [Color(0xFF002B7F), Color(0xFFFCD116), Color(0xFFCE1126)],
  '🇧🇬': [Color(0xFFFFFFFF), Color(0xFF00966E), Color(0xFFD62612)],
  '🇬🇷': [Color(0xFF0D5EAF), Color(0xFFFFFFFF)],
  '🇹🇷': [Color(0xFFE30A17), Color(0xFFFFFFFF)],
  '🇷🇺': [Color(0xFFFFFFFF), Color(0xFF0039A6), Color(0xFFD52B1E)],
  '🇺🇦': [Color(0xFF005BBB), Color(0xFFFFD500)],
  '🇭🇷': [Color(0xFFFF0000), Color(0xFFFFFFFF), Color(0xFF171796)],
  '🇷🇸': [Color(0xFFC6363C), Color(0xFF0C4076), Color(0xFFFFFFFF)],
  '🇸🇰': [Color(0xFFFFFFFF), Color(0xFF0B4FCD), Color(0xFFED1C24)],
  '🇸🇮': [Color(0xFF003DA5), Color(0xFFFFFFFF), Color(0xFFED1C24)],
  '🇦🇱': [Color(0xFFE41E20), Color(0xFF000000)],
  '🇪🇪': [Color(0xFF0072CE), Color(0xFF000000), Color(0xFFFFFFFF)],
  '🇱🇻': [Color(0xFF9E3039), Color(0xFFFFFFFF)],
  '🇱🇹': [Color(0xFFFDB913), Color(0xFF006A44), Color(0xFFC1272D)],
  '🇮🇪': [Color(0xFF169B62), Color(0xFFFFFFFF), Color(0xFFFF8200)],
  '🇮🇸': [Color(0xFF003897), Color(0xFFFFFFFF), Color(0xFFD72828)],
  '🇱🇺': [Color(0xFFEF3340), Color(0xFFFFFFFF), Color(0xFF00A3E0)],
  '🇲🇹': [Color(0xFFFFFFFF), Color(0xFFCF142B)],
  '🇧🇾': [Color(0xFFCF101A), Color(0xFF007F00)],
  '🇺🇿': [Color(0xFF1EB53A), Color(0xFFFFFFFF), Color(0xFF009FCA)],
  '🇰🇿': [Color(0xFF00AFCA), Color(0xFFFFD700)],
  '🇨🇳': [Color(0xFFDE2910), Color(0xFFFFDE00)],
  '🇯🇵': [Color(0xFFFFFFFF), Color(0xFFBC002D)],
  '🇰🇷': [Color(0xFFFFFFFF), Color(0xFFC60C30), Color(0xFF003478)],
  '🇮🇳': [Color(0xFFFF9933), Color(0xFFFFFFFF), Color(0xFF138808)],
  '🇧🇷': [Color(0xFF009C3B), Color(0xFFFFDF00), Color(0xFF002776)],
  '🇲🇽': [Color(0xFF006847), Color(0xFFFFFFFF), Color(0xFFCE1126)],
  '🇦🇷': [Color(0xFF74ACDF), Color(0xFFFFFFFF)],
  '🇨🇴': [Color(0xFFFCD116), Color(0xFF003893), Color(0xFFCE1126)],
  '🇵🇪': [Color(0xFFD91023), Color(0xFFFFFFFF)],
  '🇨🇱': [Color(0xFFD52B1E), Color(0xFFFFFFFF), Color(0xFF0032A0)],
  '🇻🇪': [Color(0xFFCF142B), Color(0xFF00247D), Color(0xFFFFD700)],
  '🇪🇨': [Color(0xFFFFD100), Color(0xFF003893), Color(0xFFD40000)],
  '🇧🇴': [Color(0xFFD52B1E), Color(0xFFF4E400), Color(0xFF007A3D)],
  '🇵🇾': [Color(0xFFD52B1E), Color(0xFFFFFFFF), Color(0xFF0038A8)],
  '🇺🇾': [Color(0xFFFFFFFF), Color(0xFF5294C3)],
  '🇬🇹': [Color(0xFF4997D0), Color(0xFFFFFFFF)],
  '🇭🇳': [Color(0xFF0073CF), Color(0xFFFFFFFF)],
  '🇳🇮': [Color(0xFF3A75C4), Color(0xFFFFFFFF)],
  '🇨🇷': [Color(0xFF002B7F), Color(0xFFFFFFFF), Color(0xFFCE1126)],
  '🇵🇦': [Color(0xFFFFFFFF), Color(0xFF005293), Color(0xFFD21034)],
  '🇨🇺': [Color(0xFF002A8F), Color(0xFFFFFFFF), Color(0xFFCC0001)],
  '🇩🇴': [Color(0xFF002D62), Color(0xFFFFFFFF), Color(0xFFCF142B)],
  '🇯🇲': [Color(0xFF000000), Color(0xFFFFB60A), Color(0xFF009B3A)],
  '🇭🇹': [Color(0xFF00209F), Color(0xFFD21034)],
  '🇺🇸': [Color(0xFFB22234), Color(0xFFFFFFFF), Color(0xFF3C3B6E)],
  '🇨🇦': [Color(0xFFFF0000), Color(0xFFFFFFFF)],
  '🇸🇦': [Color(0xFF006C35), Color(0xFFFFFFFF)],
  '🇮🇷': [Color(0xFF239F40), Color(0xFFFFFFFF), Color(0xFFDA0000)],
  '🇮🇶': [Color(0xFFCE1126), Color(0xFFFFFFFF), Color(0xFF000000)],
  '🇸🇾': [Color(0xFFCE1126), Color(0xFFFFFFFF), Color(0xFF000000)],
  '🇯🇴': [Color(0xFF007A3D), Color(0xFFFFFFFF), Color(0xFFCE1126)],
  '🇮🇱': [Color(0xFFFFFFFF), Color(0xFF0038B8)],
  '🇦🇪': [Color(0xFF00732F), Color(0xFFFFFFFF), Color(0xFF000000), Color(0xFFFF0000)],
  '🇶🇦': [Color(0xFF8D1B3D), Color(0xFFFFFFFF)],
  '🇰🇼': [Color(0xFF007A3D), Color(0xFFFFFFFF), Color(0xFFCE1126)],
  '🇴🇲': [Color(0xFFDB161B), Color(0xFFFFFFFF), Color(0xFF00A651)],
  '🇾🇪': [Color(0xFFCE1126), Color(0xFFFFFFFF), Color(0xFF000000)],
  '🇵🇰': [Color(0xFF01411C), Color(0xFFFFFFFF)],
  '🇧🇩': [Color(0xFF006A4E), Color(0xFFF42A41)],
  '🇳🇵': [Color(0xFFFFFFFF), Color(0xFFDC143C), Color(0xFF003893)],
  '🇹🇭': [Color(0xFFA51931), Color(0xFFFFFFFF), Color(0xFF2D2A4A)],
  '🇻🇳': [Color(0xFFDA251D), Color(0xFFFFFF00)],
  '🇲🇲': [Color(0xFFFFCB00), Color(0xFF34B233), Color(0xFFEA2839)],
  '🇰🇭': [Color(0xFF032EA1), Color(0xFFE00025)],
  '🇮🇩': [Color(0xFFCE1126), Color(0xFFFFFFFF)],
  '🇵🇭': [Color(0xFF0038A8), Color(0xFFFFFFFF), Color(0xFFCE1126)],
  '🇲🇾': [Color(0xFFCC0001), Color(0xFFFFFFFF), Color(0xFF010066)],
  '🇸🇬': [Color(0xFFEF3340), Color(0xFFFFFFFF)],
  '🇳🇬': [Color(0xFF008751), Color(0xFFFFFFFF)],
  '🇪🇹': [Color(0xFF078930), Color(0xFFFCDD09), Color(0xFFDA121A)],
  '🇰🇪': [Color(0xFF006600), Color(0xFFFFFFFF), Color(0xFFBB0000)],
  '🇬🇭': [Color(0xFF006B3F), Color(0xFFFCD116), Color(0xFFCE1126)],
  '🇹🇿': [Color(0xFF1EB53A), Color(0xFFFFCD00), Color(0xFF000000)],
  '🇨🇩': [Color(0xFF007FFF), Color(0xFFFFCD00), Color(0xFFCE1126)],
  '🇿🇦': [Color(0xFF007A4D), Color(0xFFFFFFFF), Color(0xFFFFB81C), Color(0xFFDE3831)],
  '🇲🇦': [Color(0xFFC1272D), Color(0xFF006233)],
  '🇦🇴': [Color(0xFFCC0000), Color(0xFF000000), Color(0xFFFFCD00)],
  '🇨🇲': [Color(0xFF007A5E), Color(0xFFCE1126), Color(0xFFFCD116)],
  '🇸🇩': [Color(0xFFD21034), Color(0xFFFFFFFF), Color(0xFF000000)],
  '🇲🇿': [Color(0xFF009A44), Color(0xFFFFFFFF), Color(0xFFE4BE10)],
  '🇿🇲': [Color(0xFF198A00), Color(0xFFFFFFFF), Color(0xFFFF8400)],
  '🇺🇬': [Color(0xFF000000), Color(0xFFFFCD00), Color(0xFFDE3108)],
  '🇸🇳': [Color(0xFF00853F), Color(0xFFFFCD00), Color(0xFFE31B23)],
  '🇨🇮': [Color(0xFFF77F00), Color(0xFFFFFFFF), Color(0xFF009A44)],
  '🇦🇺': [Color(0xFF00008B), Color(0xFFFFFFFF), Color(0xFFFF0000)],
  '🇳🇿': [Color(0xFF00247D), Color(0xFFFFFFFF), Color(0xFFCC142E)],
};

List<Color> _getColors(String flag) =>
    _flagColors[flag] ?? [const Color(0xFF4A90D9), Colors.white];

// _colorName devuelve siempre el nombre en español (clave para loc.colorName())
String _colorName(Color c) {
  final r = (c.r * 255).round(), g = (c.g * 255).round(),
      b = (c.b * 255).round();
  if (r > 180 && g < 80  && b < 80)  return 'Rojo';
  if (r > 180 && g > 180 && b < 80)  return 'Amarillo';
  if (r < 80  && g > 120 && b < 80)  return 'Verde';
  if (r < 80  && g < 80  && b > 150) return 'Azul';
  if (r > 200 && g > 200 && b > 200) return 'Blanco';
  if (r < 50  && g < 50  && b < 50)  return 'Negro';
  if (r > 180 && g > 100 && b < 50)  return 'Naranja';
  if (r > 150 && g < 80  && b > 100) return 'Morado';
  if (r > 150 && g > 100 && b < 80)  return 'Dorado';
  return 'Gris';
}

// ─────────────────────────────────────────────────────────────────────────────
//  PANTALLA SELECTOR DE MODO
// ─────────────────────────────────────────────────────────────────────────────
class TriviaScreen extends StatefulWidget {
  final TriviaMode mode;
  const TriviaScreen({super.key, required this.mode});
  @override
  State<TriviaScreen> createState() => _TriviaScreenState();
}

class _TriviaScreenState extends State<TriviaScreen> {
  final _auth = AuthService();
  int? _record;

  bool get _isFlags => widget.mode == TriviaMode.flags;

  @override
  void initState() {
    super.initState();
    _loadRecord();
  }

  Future<void> _loadRecord() async {
    final r = await _auth.getTriviaRecord(widget.mode);
    if (mounted) setState(() => _record = r);
  }

  Future<void> _open(TriviaSubMode sub) async {
    await Navigator.push(context, MaterialPageRoute(
        builder: (_) => _TriviaGame(mode: widget.mode, subMode: sub)));
    _loadRecord(); // por si ha batido su récord
  }

  @override
  Widget build(BuildContext context) {
    final loc    = context.watch<LanguageProvider>().loc;
    final accent = _isFlags ? const Color(0xFFFF6B35) : const Color(0xFF00C9A7);
    final dark   = _isFlags ? const Color(0xFF7A2200) : const Color(0xFF004D40);
    final sample = _isFlags
        ? const ['🇪🇸', '🇯🇵', '🇧🇷', '🇨🇦', '🇰🇪', '🇮🇹']
        : const ['Madrid', 'Tokio', 'Brasilia', 'Ottawa', 'Nairobi', 'Roma'];

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        accent: accent,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: _isFlags ? loc.menuFlags : loc.menuCapitals,
            subtitle: loc.triviaChooseMode,
            emoji: _isFlags ? '🚩' : '🏛️',
            accent: accent),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // ── Portada ───────────────────────────────────────────────
                GeoAppear(child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(colors: [accent, dark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    border: Border.all(color: Colors.white.withAlpha(45)),
                    boxShadow: [BoxShadow(color: accent.withAlpha(70),
                        blurRadius: 20, offset: const Offset(0, 8))]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_isFlags ? loc.triviaModeFlags
                                    : loc.triviaModeCapitals,
                          style: const TextStyle(color: Colors.white,
                              fontSize: 20, fontWeight: FontWeight.w900,
                              letterSpacing: 1.5)),
                      const SizedBox(height: 4),
                      Text(_isFlags ? loc.triviaFlagQuestion
                                    : loc.triviaCapitalQuestion,
                          style: TextStyle(color: Colors.white.withAlpha(200),
                              fontSize: 13)),
                      const SizedBox(height: 16),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final s in sample)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: _isFlags ? 8 : 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(50),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withAlpha(50))),
                            child: Text(s, style: TextStyle(
                                color: Colors.white,
                                fontSize: _isFlags ? 22 : 13,
                                fontWeight: FontWeight.w700))),
                      ]),
                      const SizedBox(height: 16),
                      Row(children: [
                        const Text('🏆', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(
                          _record == null
                              ? '${loc.triviaRecord}: …'
                              : '${loc.triviaRecord}: ${_record!} '
                                '${loc.triviaConsecutive}',
                          style: const TextStyle(color: Colors.white,
                              fontSize: 13, fontWeight: FontWeight.w800)),
                      ]),
                    ]))),

                const SizedBox(height: 20),
                GeoSectionTitle(loc.triviaChooseMode, color: accent),

                GeoAppear(index: 1, child: _ModeCard(
                  icon: '📚',
                  title: loc.triviaCampaign,
                  subtitle: loc.triviaCampaignSub,
                  tags: [loc.tagNoTime, loc.tagAllCountries, loc.tagFreeHints],
                  color: const Color(0xFF8B5CF6),
                  onTap: () => _open(TriviaSubMode.campaign))),
                const SizedBox(height: 14),
                GeoAppear(index: 2, child: _ModeCard(
                  icon: '⚡',
                  title: loc.triviaSurvival,
                  subtitle: loc.triviaSurvivalSub,
                  tags: [
                    loc.tag10s,
                    loc.tagOneMistake,
                    if (_record != null && _record! > 0) loc.tagBeat(_record!),
                  ],
                  color: accent,
                  onTap: () => _open(TriviaSubMode.survival))),
              ]),
          ))),
        ])),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String icon, title, subtitle;
  final List<String> tags;
  final Color color;
  final VoidCallback onTap;
  const _ModeCard({required this.icon, required this.title,
      required this.subtitle, required this.tags,
      required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GeoCard(
    accent: color,
    onTap: onTap,
    padding: const EdgeInsets.all(18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
                colors: [color.withAlpha(90), color.withAlpha(35)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: color.withAlpha(140))),
          child: Center(child: Text(icon,
              style: const TextStyle(fontSize: 28)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color,
                fontWeight: FontWeight.w900, fontSize: 19)),
            const SizedBox(height: 3),
            Text(subtitle, style: TextStyle(
                color: Colors.white.withAlpha(150), fontSize: 12.5)),
          ])),
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle, color: color.withAlpha(35)),
          child: Icon(Icons.play_arrow_rounded, color: color, size: 22)),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final t in tags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withAlpha(60))),
            child: Text(t, style: TextStyle(color: color.withAlpha(230),
                fontSize: 11, fontWeight: FontWeight.w700))),
      ]),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  JUEGO PRINCIPAL
// ─────────────────────────────────────────────────────────────────────────────
class _TriviaGame extends StatefulWidget {
  final TriviaMode mode;
  final TriviaSubMode subMode;
  const _TriviaGame({required this.mode, required this.subMode});
  @override
  State<_TriviaGame> createState() => _TriviaGameState();
}

class _TriviaGameState extends State<_TriviaGame> with TickerProviderStateMixin {
  final _auth = AuthService();
  final _rng  = Random();

  late List<int> _deck;
  int  _deckPos       = 0;
  int  _streak        = 0;
  int  _totalAnswered = 0;
  int  _totalCorrect  = 0;
  int  _personalBest  = 0;
  bool _gameOver      = false;
  bool _campaignDone  = false;
  bool _answered      = false;
  int? _chosenOpt;
  bool _isNewRecord   = false;
  bool _showHint      = false;

  late int       _correctIdx;
  late List<int> _opts;

  static const _totalSec = 10.0;
  double _timeLeft = _totalSec;
  Timer? _ticker;

  late AnimationController _cardCtrl, _shakeCtrl, _pulseCtrl, _correctCtrl;
  late Animation<Offset>   _cardSlide;
  late Animation<double>   _shakeAnim, _pulseAnim, _correctAnim;
  final List<AnimationController> _optCtrl = [];
  final List<Animation<double>>   _optAnim = [];

  bool get _isFlags    => widget.mode == TriviaMode.flags;
  bool get _isSurvival => widget.subMode == TriviaSubMode.survival;
  Color get _accent    => _isFlags ? const Color(0xFFFF6B35) : const Color(0xFF00C9A7);
  Color get _accentD   => _isFlags ? const Color(0xFFCC3A00) : const Color(0xFF007A65);
  Color get _accentBg  => _isFlags ? const Color(0xFF1E0B00) : const Color(0xFF001F1A);

  // Acceso centralizado al loc — evita repetir context.read en cada método
  AppLocalizations get _loc =>
      context.read<LanguageProvider>().loc;

  @override
  void initState() {
    super.initState();
    _cardCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 420));
    _cardSlide = Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));
    _shakeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));
    _pulseCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 450));
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.elasticOut);
    _correctCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 600));
    _correctAnim = CurvedAnimation(parent: _correctCtrl, curve: Curves.easeOut);
    for (int i = 0; i < 4; i++) {
      final c = AnimationController(vsync: this,
          duration: const Duration(milliseconds: 320));
      _optCtrl.add(c);
      _optAnim.add(CurvedAnimation(parent: c, curve: Curves.easeOutBack));
    }
    _buildDeck();
    if (_isSurvival) _loadBest();
    _nextQuestion();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _cardCtrl.dispose(); _shakeCtrl.dispose();
    _pulseCtrl.dispose(); _correctCtrl.dispose();
    for (final c in _optCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  void _buildDeck() {
    _deck = List.generate(WorldData.length, (i) => i)..shuffle(_rng);
    _deckPos = 0;
  }

  Future<void> _loadBest() async {
    final pb = await _auth.getTriviaRecord(widget.mode);
    if (mounted) setState(() => _personalBest = pb);
  }

  void _nextQuestion() {
    if (!_isSurvival && _deckPos >= _deck.length) {
      if (mounted) setState(() => _campaignDone = true);
      return;
    }
    if (_deckPos >= _deck.length) _buildDeck();
    _correctIdx = _deck[_deckPos++];
    final wrong = List.generate(WorldData.length, (i) => i)
      ..remove(_correctIdx)..shuffle(_rng);
    _opts = [_correctIdx, wrong[0], wrong[1], wrong[2]]..shuffle(_rng);
    _timeLeft = _totalSec;
    setState(() { _answered = false; _chosenOpt = null; _showHint = false; });
    _cardCtrl.forward(from: 0);
    _shakeCtrl.reset();
    for (int i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: 60 + i * 55), () {
        if (mounted) _optCtrl[i].forward(from: 0);
      });
    }
    if (_isSurvival) _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft -= 0.05);
      if (_timeLeft <= 0) { t.cancel(); _timeLeft = 0; _onTimeout(); }
    });
  }

  void _onTimeout() {
    if (_answered) return;
    HapticFeedback.heavyImpact();
    _shakeCtrl.forward(from: 0);
    setState(() { _answered = true; _chosenOpt = null; _totalAnswered++; });
    if (_isSurvival) {
      Future.delayed(const Duration(milliseconds: 1500), _endGame);
    } else {
      Future.delayed(const Duration(milliseconds: 1400),
          () { if (mounted) _nextQuestion(); });
    }
  }

  void _onTap(int optIdx) {
    if (_answered || _gameOver) return;
    _ticker?.cancel();
    final correctOpt = _opts.indexOf(_correctIdx);
    final ok = (optIdx == correctOpt);
    setState(() {
      _answered = true; _chosenOpt = optIdx; _totalAnswered++;
      if (ok) _totalCorrect++;
    });
    if (ok) {
      HapticFeedback.mediumImpact();
      _pulseCtrl.forward(from: 0);
      if (_isSurvival) _correctCtrl.forward(from: 0);
      setState(() => _streak++);
      final delay = _isSurvival ? 850 : 1200;
      Future.delayed(Duration(milliseconds: delay), () {
        if (!mounted) return;
        _correctCtrl.reset();
        _nextQuestion();
      });
    } else {
      HapticFeedback.heavyImpact();
      _shakeCtrl.forward(from: 0);
      if (_isSurvival) {
        Future.delayed(const Duration(milliseconds: 1500), _endGame);
      } else {
        Future.delayed(const Duration(milliseconds: 1200),
            () { if (mounted) _nextQuestion(); });
      }
    }
  }

  void _onHint() {
    setState(() => _showHint = true);
    if (_isSurvival) _timeLeft = (_timeLeft - 3.0).clamp(0.0, _totalSec);
  }

  Future<void> _endGame() async {
    if (!mounted) return;
    bool newRec = false;
    if (_isSurvival) newRec = await _auth.saveTriviaRecord(widget.mode, _streak);
    if (!mounted) return;
    setState(() {
      _gameOver = true; _isNewRecord = newRec;
      if (_streak > _personalBest) _personalBest = _streak;
    });
  }

  void _restart() {
    _ticker?.cancel(); _buildDeck();
    setState(() {
      _streak = 0; _totalAnswered = 0; _totalCorrect = 0;
      _gameOver = false; _campaignDone = false; _answered = false;
      _chosenOpt = null; _isNewRecord = false; _showHint = false;
    });
    _nextQuestion();
  }

  @override
  Widget build(BuildContext context) {
    if (_gameOver && _isSurvival) return _buildGameOver();
    if (_campaignDone && !_isSurvival) return _buildCampaignComplete();
    return _buildGame();
  }

  // ── Juego ──────────────────────────────────────────────────────────────────
  Widget _buildGame() => Scaffold(
    backgroundColor: _kBgDeep,
    body: AnimatedBuilder(
      animation: _correctAnim,
      builder: (_, child) => Container(
        color: (_isSurvival && _correctAnim.value > 0)
            ? Colors.greenAccent.withAlpha((_correctAnim.value * 22).toInt())
            : Colors.transparent,
        child: child),
      child: SafeArea(child: DefaultTextStyle(
        style: const TextStyle(decoration: TextDecoration.none, color: Colors.white),
        child: Column(children: [
          _buildTopBar(),
          Expanded(child: Column(children: [
            const SizedBox(height: 14),
            SlideTransition(position: _cardSlide,
                child: FadeTransition(opacity: _cardCtrl, child: _buildCard())),
            const SizedBox(height: 16),
            Expanded(child: _buildOptions()),
            const SizedBox(height: 8),
          ])),
        ]),
      )),
    ),
  );

  Widget _buildTopBar() {
    final loc    = context.watch<LanguageProvider>().loc;
    final frac   = (_timeLeft / _totalSec).clamp(0.0, 1.0);
    final tColor = frac > 0.5 ? _accent : frac > 0.25 ? Colors.amber : Colors.redAccent;
    final mult   = _streak >= 20 ? '×4' : _streak >= 10 ? '×3'
        : _streak >= 5 ? '×2' : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: _kBgCard,
        border: Border(bottom: BorderSide(color: _accent.withAlpha(30)))),
      child: Column(children: [
        Row(children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withAlpha(8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withAlpha(18))),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white54, size: 15))),
          const SizedBox(width: 10),
          Text(_isFlags ? '🚩' : '🏛️', style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 5),
          Text(_isFlags ? loc.menuFlags : loc.menuCapitals,
              style: TextStyle(color: _accent,
                  fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _isSurvival
                  ? Colors.redAccent.withAlpha(22)
                  : const Color(0xFF6C3CE1).withAlpha(22),
              borderRadius: BorderRadius.circular(6)),
            child: Text(
              _isSurvival
                  ? '⚡ ${loc.triviaSurvival}'
                  : '📚 ${loc.triviaCampaign}',
              style: TextStyle(
                  color: _isSurvival ? Colors.redAccent : const Color(0xFFB39DDB),
                  fontSize: 10, fontWeight: FontWeight.w700))),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withAlpha(8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withAlpha(15))),
            child: Text('#${_totalAnswered + 1}',
                style: const TextStyle(
                    color: Colors.white54, fontSize: 12,
                    fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          AnimatedBuilder(animation: _pulseAnim, builder: (_, __) => Transform.scale(
            scale: 1.0 + _pulseAnim.value * 0.20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: _accent.withAlpha(22),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _accent.withAlpha(80))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('🔥', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text('$_streak', style: TextStyle(color: _accent,
                    fontWeight: FontWeight.w900,
                    fontSize: _streak >= 10 ? 20 : 17)),
                if (mult != null) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(color: Colors.amber.withAlpha(30),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(mult, style: const TextStyle(
                        color: Colors.amber, fontSize: 10,
                        fontWeight: FontWeight.w900))),
                ],
              ])))),
        ]),
        if (_isSurvival) ...[
          const SizedBox(height: 10),
          LayoutBuilder(builder: (_, box) {
            final w = box.maxWidth;
            return Stack(children: [
              Container(height: 6, decoration: BoxDecoration(
                  color: Colors.white.withAlpha(8),
                  borderRadius: BorderRadius.circular(4))),
              AnimatedContainer(duration: const Duration(milliseconds: 50),
                  height: 6, width: w * frac,
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [tColor.withAlpha(200), tColor]),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(
                          color: tColor.withAlpha(110), blurRadius: 8)])),
              ...([0.75, 0.50, 0.25].map((p) => Positioned(
                  left: w * p - 0.5, top: 0,
                  child: Container(width: 1, height: 6,
                      color: Colors.white.withAlpha(15))))),
            ]);
          }),
          const SizedBox(height: 3),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${_timeLeft.ceil()}s', style: TextStyle(
                color: tColor.withAlpha(180), fontSize: 10,
                fontWeight: FontWeight.bold)),
            if (_totalAnswered > 0)
              Text(
                '${(_totalCorrect / _totalAnswered * 100).toStringAsFixed(0)}% ${loc.triviaAccuracy.toLowerCase()}',
                style: const TextStyle(color: Colors.white24, fontSize: 10)),
          ]),
        ],
      ]),
    );
  }

  Widget _buildCard() {
    final loc     = context.watch<LanguageProvider>().loc;
    final flag    = WorldData.flag(_correctIdx);
    final capital = WorldData.capital(_correctIdx);
    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (_, child) {
        final dx = sin(_shakeAnim.value * pi * 7) * 10 * (1 - _shakeAnim.value);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(width: double.infinity,
          decoration: BoxDecoration(color: _accentBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: _accent.withAlpha(50), width: 1.5),
            boxShadow: [
              BoxShadow(color: _accent.withAlpha(28), blurRadius: 28,
                  offset: const Offset(0, 8)),
              BoxShadow(color: Colors.black.withAlpha(80), blurRadius: 10,
                  offset: const Offset(0, 3)),
            ]),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(color: _accent.withAlpha(12),
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25), topRight: Radius.circular(25)),
                border: Border(bottom: BorderSide(color: _accent.withAlpha(25)))),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _accent.withAlpha(25),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    _isFlags ? loc.triviaIdentifyFlag : loc.triviaIdentifyCountry,
                    style: TextStyle(color: _accent, fontSize: 9,
                        fontWeight: FontWeight.w900, letterSpacing: 1.5))),
                const Spacer(),
                if (!_isFlags && !_showHint && !_answered)
                  GestureDetector(onTap: _onHint,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.amber.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.withAlpha(60))),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.palette_outlined,
                            color: Colors.amber, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          _isSurvival
                              ? loc.triviaColorHintCost
                              : loc.triviaColorHintFree,
                          style: const TextStyle(color: Colors.amber,
                              fontSize: 10, fontWeight: FontWeight.bold)),
                      ]))),
              ])),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: _isFlags
                  ? _flagContent(flag, loc)
                  : _capitalContent(capital, flag, loc)),
          ])),
      ),
    );
  }

  Widget _flagContent(String flag, AppLocalizations loc) => Column(children: [
    Container(padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withAlpha(6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(15)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(60),
            blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(children: [
        Text(flag, style: const TextStyle(fontSize: 96,
            shadows: [Shadow(blurRadius: 12, color: Colors.black38)])),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (_) => Container(
                width: 4, height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(shape: BoxShape.circle,
                    color: Colors.white.withAlpha(25))))),
      ])),
    const SizedBox(height: 14),
    Text(loc.triviaFlagQuestion,
        style: TextStyle(color: Colors.white.withAlpha(110), fontSize: 13),
        textAlign: TextAlign.center),
  ]);

  Widget _capitalContent(
      String capital, String flag, AppLocalizations loc) {
    final colors     = _getColors(flag);
    final hintColor  = colors[_correctIdx % colors.length];
    final colorLabel = loc.colorName(_colorName(hintColor)); // ← localizado

    return Column(children: [
      Text(capital, style: const TextStyle(color: Colors.white, fontSize: 38,
          fontWeight: FontWeight.w900, letterSpacing: -0.5),
          textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(loc.triviaCapitalQuestion,
          style: TextStyle(color: Colors.white.withAlpha(110), fontSize: 13),
          textAlign: TextAlign.center),
      AnimatedCrossFade(
        duration: const Duration(milliseconds: 400),
        crossFadeState: _showHint || _answered
            ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        firstChild: const SizedBox(height: 12),
        secondChild: Padding(padding: const EdgeInsets.only(top: 14),
          child: Column(children: [
            if (_showHint && !_answered)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                decoration: BoxDecoration(color: Colors.amber.withAlpha(12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.amber.withAlpha(40))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 30, height: 30,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        color: hintColor,
                        border: Border.all(
                            color: Colors.white.withAlpha(60), width: 1.5),
                        boxShadow: [BoxShadow(
                            color: hintColor.withAlpha(120), blurRadius: 10)])),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(loc.triviaFlagColor,
                        style: const TextStyle(color: Colors.amber,
                            fontSize: 10, fontWeight: FontWeight.w700)),
                    Text(colorLabel, style: const TextStyle(
                        color: Colors.white, fontSize: 18,
                        fontWeight: FontWeight.w900)),
                  ]),
                ])),
            if (_answered)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.amber.withAlpha(15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.amber.withAlpha(45))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(flag, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Text(
                    loc.countryL(WorldData.country(_correctIdx)),
                    style: const TextStyle(color: Colors.white70,
                        fontSize: 14, fontWeight: FontWeight.bold)),
                ])),
          ])),
      ),
    ]);
  }

  Widget _buildOptions() {
    final loc        = context.watch<LanguageProvider>().loc;
    final correctOpt = _opts.indexOf(_correctIdx);
    const letters    = ['A', 'B', 'C', 'D'];
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(4, (i) {
          final isCor = (i == correctOpt), isChosen = (_chosenOpt == i);
          final state = !_answered ? _OptState.idle
              : isCor ? _OptState.correct
              : isChosen ? _OptState.wrong : _OptState.dim;
          return ScaleTransition(scale: _optAnim[i],
            child: _OptionTile(
              index: i, letter: letters[i],
              label: loc.countryL(WorldData.country(_opts[i])),
              state: state, accent: _accent,
              onTap: () => _onTap(i), flag: WorldData.flag(_opts[i]),
              showFlag: !_isFlags));
        })));
  }

  // ── Campaña completada ─────────────────────────────────────────────────────
  Widget _buildCampaignComplete() {
    final loc      = context.watch<LanguageProvider>().loc;
    final total    = WorldData.length;
    final accuracy = _totalAnswered > 0
        ? (_totalCorrect / _totalAnswered * 100).round() : 0;
    final perfect  = accuracy == 100;

    return Scaffold(
      backgroundColor: _kBgDeep,
      body: SafeArea(child: DefaultTextStyle(
        style: const TextStyle(decoration: TextDecoration.none,
            color: Colors.white),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(children: [
            Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context),
                child: Container(width: 38, height: 38,
                  decoration: BoxDecoration(color: Colors.white.withAlpha(8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withAlpha(18))),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white38, size: 18))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                    color: const Color(0xFF6C3CE1).withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF6C3CE1).withAlpha(60))),
                child: Text(
                  _isFlags
                      ? '🚩 ${loc.menuFlags}'
                      : '🏛️ ${loc.menuCapitals}',
                  style: const TextStyle(color: Color(0xFFB39DDB),
                      fontWeight: FontWeight.bold, fontSize: 13))),
            ]),

            const SizedBox(height: 36),

            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (_, v, __) => Transform.scale(scale: v,
                child: Stack(alignment: Alignment.center, children: [
                  Container(width: 140, height: 140, decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF6C3CE1).withAlpha(20))),
                  Container(width: 110, height: 110, decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kBgCard,
                      border: Border.all(
                          color: const Color(0xFF6C3CE1).withAlpha(70), width: 2),
                      boxShadow: [BoxShadow(
                          color: const Color(0xFF6C3CE1).withAlpha(60),
                          blurRadius: 28)])),
                  Text(perfect ? '🏆' : '🎓',
                      style: const TextStyle(fontSize: 52)),
                ]))),

            const SizedBox(height: 22),

            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFFFFFFFF),
                    Color(0xFFB39DDB)]).createShader(b),
              child: Text(
                perfect ? loc.triviaPerfect : loc.triviaRoundComplete,
                style: const TextStyle(color: Colors.white, fontSize: 28,
                    fontWeight: FontWeight.w900, letterSpacing: 1.5))),
            const SizedBox(height: 8),
            Text(loc.triviaSeenAllCountries(total),
                style: TextStyle(
                    color: Colors.white.withAlpha(100), fontSize: 14)),

            const SizedBox(height: 32),

            Container(padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: _kBgCard,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withAlpha(12))),
              child: Column(children: [
                Row(children: [
                  _StatTile(emoji: '✅', label: loc.triviaCorrectAnswers,
                      value: '$_totalCorrect', color: Colors.greenAccent),
                  _vDivider(),
                  _StatTile(emoji: '❌', label: loc.triviaWrongAnswers,
                      value: '${_totalAnswered - _totalCorrect}',
                      color: Colors.redAccent),
                ]),
                Divider(color: Colors.white.withAlpha(10), height: 24),
                Row(children: [
                  _StatTile(emoji: '🎯', label: loc.triviaAccuracy,
                      value: '$accuracy%',
                      color: accuracy >= 80 ? Colors.greenAccent
                          : accuracy >= 50 ? Colors.amber : Colors.redAccent),
                  _vDivider(),
                  _StatTile(emoji: '🌍', label: loc.triviaCountries,
                      value: '$total',
                      color: const Color(0xFFB39DDB)),
                ]),
              ])),

            if (perfect) ...[
              const SizedBox(height: 20),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (_, v, __) => Transform.scale(scale: v,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF6C3CE1), Color(0xFF3A1A9E)]),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(
                            color: const Color(0xFF6C3CE1).withAlpha(100),
                            blurRadius: 20)]),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Text('⭐', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(loc.triviaNoMistakes,
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.w900, fontSize: 15,
                              letterSpacing: 1)),
                    ])))),
            ],

            const SizedBox(height: 36),

            SizedBox(width: double.infinity, height: 54,
              child: DecoratedBox(decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF6C3CE1)]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFF6C3CE1).withAlpha(100),
                      blurRadius: 16, offset: const Offset(0, 5))]),
                child: ElevatedButton.icon(onPressed: _restart,
                  icon: const Icon(Icons.replay_rounded,
                      color: Colors.white, size: 20),
                  label: Text(loc.triviaPlayAnotherRound,
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w900, fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)))))),

            const SizedBox(height: 12),

            SizedBox(width: double.infinity, height: 48,
              child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home_rounded, size: 18),
                  label: Text(loc.triviaGoHome),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white60,
                      side: BorderSide(
                          color: Colors.white.withAlpha(20), width: 1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))))),
          ])),
      )),
    );
  }

  // ── Game Over (supervivencia) ──────────────────────────────────────────────
  Widget _buildGameOver() {
    final loc      = context.watch<LanguageProvider>().loc;
    final accuracy = _totalAnswered > 0
        ? (_totalCorrect / _totalAnswered * 100).round() : 0;
    final emoji = _streak == 0 ? '😔'
        : _streak < 5 ? '💪'
        : _streak < 15 ? '🎯'
        : _streak < 30 ? '🌟' : '🏆';

    return Scaffold(
      backgroundColor: _kBgDeep,
      body: SafeArea(child: DefaultTextStyle(
        style: const TextStyle(decoration: TextDecoration.none,
            color: Colors.white),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(children: [
            Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context),
                child: Container(width: 38, height: 38,
                  decoration: BoxDecoration(color: Colors.white.withAlpha(8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withAlpha(18))),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white38, size: 18))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: _accent.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _accent.withAlpha(50))),
                child: Text(
                  _isFlags
                      ? '🚩 ${loc.menuFlags}'
                      : '🏛️ ${loc.menuCapitals}',
                  style: TextStyle(color: _accent,
                      fontWeight: FontWeight.bold, fontSize: 13))),
            ]),
            const SizedBox(height: 28),

            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, v, __) => Transform.scale(scale: v,
                child: Stack(alignment: Alignment.center, children: [
                  Container(width: 130, height: 130, decoration: BoxDecoration(
                      shape: BoxShape.circle, color: _accent.withAlpha(18))),
                  Container(width: 100, height: 100, decoration: BoxDecoration(
                      shape: BoxShape.circle, color: _accentBg,
                      border: Border.all(color: _accent.withAlpha(60), width: 2),
                      boxShadow: [BoxShadow(
                          color: _accent.withAlpha(50), blurRadius: 24)])),
                  Text(emoji, style: const TextStyle(fontSize: 48)),
                ]))),

            const SizedBox(height: 20),

            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: _streak),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Column(children: [
                ShaderMask(
                  shaderCallback: (b) => LinearGradient(
                      colors: [_accent, Colors.white, _accent]).createShader(b),
                  child: Text('$v', style: const TextStyle(color: Colors.white,
                      fontSize: 86, fontWeight: FontWeight.w900, height: 1.0))),
                Text(loc.triviaConsecutive, style: TextStyle(
                    color: Colors.white.withAlpha(100), fontSize: 14)),
              ])),

            const SizedBox(height: 24),

            Container(padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: _kBgCard,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withAlpha(12))),
              child: Column(children: [
                Row(children: [
                  _StatTile(emoji: '🏆', label: loc.triviaRecord,
                      value: '$_personalBest',
                      color: _isNewRecord ? Colors.greenAccent : Colors.amber,
                      highlight: _isNewRecord),
                  _vDivider(),
                  _StatTile(emoji: '🎯', label: loc.triviaAccuracy,
                      value: '$accuracy%',
                      color: accuracy >= 80 ? Colors.greenAccent
                          : accuracy >= 50 ? Colors.amber : Colors.redAccent),
                ]),
                Divider(color: Colors.white.withAlpha(10), height: 20),
                Row(children: [
                  _StatTile(emoji: '✅', label: loc.triviaCorrectAnswers,
                      value: '$_totalCorrect', color: Colors.greenAccent),
                  _vDivider(),
                  _StatTile(emoji: '❌', label: loc.triviaWrongAnswers,
                      value: '${_totalAnswered - _totalCorrect}',
                      color: Colors.redAccent),
                ]),
              ])),

            if (_isNewRecord) ...[
              const SizedBox(height: 18),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 650),
                curve: Curves.elasticOut,
                builder: (_, v, __) => Transform.scale(scale: v,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [_accent, _accentD]),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(
                            color: _accent.withAlpha(90), blurRadius: 20)]),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Text('🎉', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(loc.triviaNewRecord,
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.w900, fontSize: 15,
                              letterSpacing: 1)),
                    ]))))],

            const SizedBox(height: 32),

            Column(children: [
              SizedBox(width: double.infinity, height: 54,
                child: DecoratedBox(decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_accent, _accentD]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: _accent.withAlpha(90),
                        blurRadius: 16, offset: const Offset(0, 5))]),
                  child: ElevatedButton.icon(onPressed: _restart,
                    icon: const Icon(Icons.replay_rounded,
                        color: Colors.white, size: 20),
                    label: Text(loc.btnPlayAgain,
                        style: const TextStyle(color: Colors.white,
                            fontWeight: FontWeight.w900, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)))))),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, height: 48,
                child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home_rounded, size: 18),
                    label: Text(loc.triviaGoHome),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white60,
                        side: BorderSide(
                            color: Colors.white.withAlpha(20), width: 1),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))))),
            ]),
          ])),
      )),
    );
  }

  Widget _vDivider() => Container(width: 1, height: 50,
      color: Colors.white.withAlpha(10),
      margin: const EdgeInsets.symmetric(horizontal: 8));
}

// ─────────────────────────────────────────────────────────────────────────────
enum _OptState { idle, correct, wrong, dim }

class _OptionTile extends StatelessWidget {
  final int index;
  final String letter, label, flag;
  final _OptState state;
  final Color accent;
  final VoidCallback onTap;
  final bool showFlag;
  const _OptionTile({
    required this.index, required this.letter, required this.label,
    required this.flag, required this.state, required this.accent,
    required this.onTap, this.showFlag = true});

  @override
  Widget build(BuildContext context) {
    final Color bg, border, textColor, letterBg, letterText;
    IconData? trail;
    switch (state) {
      case _OptState.correct:
        bg = const Color(0xFF0D3320); border = Colors.greenAccent;
        textColor = Colors.greenAccent; letterBg = Colors.greenAccent.withAlpha(35);
        letterText = Colors.greenAccent; trail = Icons.check_circle_rounded;
      case _OptState.wrong:
        bg = const Color(0xFF2A0A0A); border = Colors.redAccent;
        textColor = Colors.redAccent; letterBg = Colors.redAccent.withAlpha(35);
        letterText = Colors.redAccent; trail = Icons.cancel_rounded;
      case _OptState.dim:
        bg = Colors.transparent; border = Colors.white.withAlpha(10);
        textColor = Colors.white24; letterBg = Colors.white.withAlpha(8);
        letterText = Colors.white24; trail = null;
      case _OptState.idle:
        bg = Colors.white.withAlpha(7); border = accent.withAlpha(50);
        textColor = Colors.white; letterBg = accent.withAlpha(22);
        letterText = accent; trail = null;
    }
    return GestureDetector(
      onTap: state == _OptState.idle ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.5),
          boxShadow: state == _OptState.correct
              ? [BoxShadow(color: Colors.greenAccent.withAlpha(40), blurRadius: 14)]
              : state == _OptState.wrong
                  ? [BoxShadow(color: Colors.redAccent.withAlpha(40), blurRadius: 14)]
                  : null),
        child: Row(children: [
          Container(width: 30, height: 30,
            decoration: BoxDecoration(color: letterBg,
                borderRadius: BorderRadius.circular(9)),
            child: Center(child: Text(letter, style: TextStyle(
                color: letterText, fontWeight: FontWeight.w900, fontSize: 13)))),
          const SizedBox(width: 12),
          if (showFlag) ...[
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10)],
          Expanded(child: Text(label, style: TextStyle(
              color: textColor, fontWeight: FontWeight.w700, fontSize: 14))),
          if (trail != null) Icon(trail, color: border, size: 22),
        ]),
      ));
  }
}

class _StatTile extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  final bool highlight;
  const _StatTile({required this.emoji, required this.label,
      required this.value, required this.color, this.highlight = false});

  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(emoji, style: const TextStyle(fontSize: 18)),
    const SizedBox(height: 4),
    TweenAnimationBuilder<double>(tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: Text(value, style: TextStyle(color: color, fontSize: 26,
          fontWeight: FontWeight.w900))),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
    if (highlight) Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: Colors.greenAccent.withAlpha(20),
          borderRadius: BorderRadius.circular(6)),
      child: const Text('NUEVO', style: TextStyle(color: Colors.greenAccent,
          fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1))),
  ]));
}