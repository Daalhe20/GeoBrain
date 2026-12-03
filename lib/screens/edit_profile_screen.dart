import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_category.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/geo_ui.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _auth     = AuthService();
  final _nameCtrl = TextEditingController();
  bool _loading   = false;
  bool _saved     = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = FirebaseAuth.instance.currentUser?.displayName ?? '';
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    final loc  = context.read<LanguageProvider>().loc;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty)    { _snack(loc.errorNameEmpty); return; }
    if (name.length < 3) { _snack(loc.errorNameShort); return; }
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await user.updateDisplayName(name);
      await FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .update({'username': name});
      if (!mounted) return;
      setState(() { _saved = true; _loading = false; });
      _snack(loc.profileUpdated, ok: true);
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      _snack('Error: $e');
    }
  }

  void _snack(String msg, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
            color: Colors.white, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
      backgroundColor: ok ? const Color(0xFF1E7A3C) : Geo.accent,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc  = context.watch<LanguageProvider>().loc;
    final user = FirebaseAuth.instance.currentUser;
    final raw  = user?.displayName ?? user?.email ?? 'U';
    final initial = raw.isNotEmpty ? raw[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        child: SafeArea(child: Column(children: [
          GeoHeader(title: loc.editProfile, subtitle: loc.profileSub,
              emoji: '🪪'),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // ── Pasaporte ─────────────────────────────────────────────
                GeoAppear(child: GeoCard(
                  accent: Geo.accent,
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Container(
                      width: 96, height: 96,
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(colors: [
                          Geo.accentL, Geo.yellow, Geo.green, Geo.accentL])),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Geo.accentL, Geo.accent, Geo.accentD])),
                        child: Center(child: Text(initial,
                            style: const TextStyle(color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 40))))),
                    const SizedBox(height: 10),
                    Text(user?.email ?? '',
                        style: TextStyle(color: Colors.white.withAlpha(110),
                            fontSize: 13)),
                    const SizedBox(height: 18),
                    Container(
                      decoration: BoxDecoration(
                        color: Geo.bgInput,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Geo.border)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 2),
                      child: TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 15, fontWeight: FontWeight.w600),
                        cursorColor: Geo.accentL,
                        decoration: InputDecoration(
                          labelText: loc.fieldUsername,
                          labelStyle: TextStyle(
                              color: Colors.white.withAlpha(90), fontSize: 13),
                          floatingLabelStyle: const TextStyle(
                              color: Geo.accentL, fontSize: 12,
                              fontWeight: FontWeight.w700),
                          prefixIcon: Icon(Icons.person_outline_rounded,
                              color: Colors.white.withAlpha(80), size: 20),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14)),
                      )),
                    const SizedBox(height: 16),
                    GeoButton(
                      label: _saved ? loc.saved : loc.saveChanges,
                      icon: _saved ? Icons.check_rounded : Icons.save_rounded,
                      loading: _loading,
                      onPressed: _save),
                  ]))),

                const SizedBox(height: 22),

                // ── Estadísticas ──────────────────────────────────────────
                GeoSectionTitle(loc.yourStats),
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: _auth.userStream(),
                  builder: (ctx, snap) {
                    final d = snap.data?.data() ?? const <String, dynamic>{};
                    int n(String k) => (d[k] as int?) ?? 0;
                    final stars = GameCategory.values
                        .fold<int>(0, (s, c) => s + n(c.totalKey));
                    final stats = [
                      ('⭐', loc.statPuzzleStars, '$stars', Geo.yellow),
                      ('🚩', loc.menuFlags, '${n('flagsRecord')}',
                          const Color(0xFFFF6B35)),
                      ('🏛️', loc.menuCapitals, '${n('capitalsRecord')}',
                          const Color(0xFF00C9A7)),
                      ('🌍', loc.menuWorldle, '${n('worldleRecord')}',
                          Geo.purple),
                      ('📊', loc.menuWorldMarket, '${n('worldMarketRecord')}',
                          Geo.accentL),
                      ('🪞', loc.modeMirror, '${n(RecordKeys.reverseFlags)}',
                          const Color(0xFFE91E63)),
                      ('🕵️', loc.modeFakeHunter, '${n(RecordKeys.trueFalse)}',
                          const Color(0xFF26A69A)),
                      ('🔢', loc.modeCensus, '${n(RecordKeys.order)}',
                          const Color(0xFFFF9800)),
                      ('🧭', loc.modeBorders, '${n(RecordKeys.neighbors)}',
                          const Color(0xFF8D6E63)),
                      ('🛂', loc.modePassport, '${n(RecordKeys.currencyLang)}',
                          const Color(0xFFFFB300)),
                      ('🗾', loc.modeSilhouettes, '${n(RecordKeys.silhouettes)}',
                          const Color(0xFF26C6DA)),
                      ('🗺️', loc.statAtlasWorld,
                          '${n(RecordKeys.nameRegion('mundo'))}',
                          const Color(0xFF5C6BC0)),
                      ('🔥', loc.statDailyStreak, '${n('dailyStreak')}',
                          const Color(0xFF7C4DFF)),
                      ('🎯', loc.statBestDaily, '${n('dailyBest')}',
                          const Color(0xFF7C4DFF)),
                      ('🔍', loc.statMagnifiers, '${n('magnifiers')}', Geo.accentL),
                    ];
                    return LayoutBuilder(builder: (ctx, box) {
                      final w = (box.maxWidth - 20) / 3;
                      return Wrap(spacing: 10, runSpacing: 10, children: [
                        for (int i = 0; i < stats.length; i++)
                          SizedBox(width: w, child: GeoAppear(
                            index: i,
                            child: _StatTile(
                              emoji: stats[i].$1, label: stats[i].$2,
                              value: stats[i].$3, color: stats[i].$4))),
                      ]);
                    });
                  }),
                const SizedBox(height: 8),
                Text(loc.recordsNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withAlpha(80),
                        fontSize: 11)),
              ]),
          ))),
        ])),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const _StatTile({required this.emoji, required this.label,
      required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    decoration: BoxDecoration(
      color: Geo.bgCard.withAlpha(230),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withAlpha(70))),
    child: Column(children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(color: color,
          fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 2),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
    ]));
}