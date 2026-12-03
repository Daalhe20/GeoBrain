import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/geo_ui.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc      = langProv.loc;

    return Scaffold(
      backgroundColor: Geo.bgDeep,
      body: GeoBackground(
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.settings,
            subtitle: '${loc.language}: ${loc.languageName}',
            emoji: '⚙️'),
          Expanded(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // ── Idioma ─────────────────────────────────────────────
                GeoSectionTitle(loc.language),
                LayoutBuilder(builder: (ctx, box) {
                  final tileW = (box.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12, runSpacing: 12,
                    children: [
                      for (final code in AppLocalizations.supported)
                        SizedBox(
                          width: tileW,
                          child: _LanguageTile(
                            item: AppLocalizations(code),
                            selected: langProv.languageCode == code,
                            onTap: () => langProv.setLanguage(code))),
                    ]);
                }),

                const SizedBox(height: 24),

                // ── Cuenta ─────────────────────────────────────────────
                GeoSectionTitle(loc.accountSection),
                _OptionTile(
                  icon: Icons.person_rounded,
                  color: Geo.accentL,
                  title: loc.editProfile,
                  subtitle: loc.editProfileSub,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const EditProfileScreen()))),

                const SizedBox(height: 24),

                // ── Acerca de ──────────────────────────────────────────
                GeoSectionTitle(loc.aboutSection),
                GeoCard(
                  child: Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                            colors: [Geo.accentL, Geo.accentD])),
                      child: const Center(child: Text('🧭',
                          style: TextStyle(fontSize: 26)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('GeoBrain', style: TextStyle(
                            color: Colors.white, fontSize: 17,
                            fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text(loc.aboutVersion,
                            style: TextStyle(
                                color: Colors.white.withAlpha(120),
                                fontSize: 12)),
                      ])),
                  ])),
              ]),
          ))),
        ])),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _LanguageTile extends StatelessWidget {
  final AppLocalizations item;
  final bool selected;
  final VoidCallback onTap;
  const _LanguageTile(
      {required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GeoPressable(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: selected ? Geo.accent.withAlpha(40) : Geo.bgCard.withAlpha(230),
        border: Border.all(
            color: selected ? Geo.accentL : Geo.border,
            width: selected ? 2 : 1.2),
        boxShadow: selected
            ? [BoxShadow(color: Geo.accent.withAlpha(60), blurRadius: 14)]
            : null),
      child: Row(children: [
        Text(item.flag, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 10),
        Expanded(child: Text(item.languageName,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w600))),
        AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: const Icon(Icons.check_circle_rounded,
              color: Geo.accentL, size: 20)),
      ])));
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final VoidCallback onTap;
  const _OptionTile({required this.icon, required this.color,
      required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => GeoCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    child: Row(children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(25),
          border: Border.all(color: color.withAlpha(90))),
        child: Icon(icon, color: color, size: 21)),
      const SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white,
              fontSize: 15, fontWeight: FontWeight.w800)),
          Text(subtitle, style: TextStyle(
              color: Colors.white.withAlpha(110), fontSize: 11.5)),
        ])),
      const Icon(Icons.chevron_right_rounded, color: Colors.white38),
    ]));
}