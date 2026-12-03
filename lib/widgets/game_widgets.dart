import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations_extra.dart';
import '../services/language_provider.dart';
import '../services/quiz_factory.dart';
import 'geo_ui.dart';
import 'silhouette_view.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Piezas compartidas por los modos rápidos
// ─────────────────────────────────────────────────────────────────────────────

enum OptionState { idle, correct, wrong, dim }

OptionState optionStateFor(int i, int? picked, int correct) {
  if (picked == null) return OptionState.idle;
  if (i == correct)   return OptionState.correct;
  if (i == picked)    return OptionState.wrong;
  return OptionState.dim;
}

/// Botón de respuesta. Si [emoji] es true muestra el texto en grande y centrado.
class OptionTile extends StatelessWidget {
  final String label;
  final bool emoji;
  final OptionState state;
  final String? letter;
  final Color accent;
  final VoidCallback? onTap;
  const OptionTile({
    super.key, required this.label, required this.state,
    required this.accent, this.emoji = false, this.letter, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    late final Color bg, border, fg;
    IconData? icon;
    switch (state) {
      case OptionState.idle:
        bg = Geo.bgCard.withAlpha(235); border = Geo.border; fg = Colors.white;
        break;
      case OptionState.correct:
        bg = Colors.green.withAlpha(45); border = Colors.greenAccent;
        fg = Colors.greenAccent; icon = Icons.check_circle_rounded;
        break;
      case OptionState.wrong:
        bg = Colors.red.withAlpha(40); border = Colors.redAccent;
        fg = Colors.redAccent; icon = Icons.cancel_rounded;
        break;
      case OptionState.dim:
        bg = Colors.white.withAlpha(6); border = Colors.white.withAlpha(15);
        fg = Colors.white38;
        break;
    }

    final content = emoji
        ? Center(child: Opacity(
            opacity: state == OptionState.dim ? 0.35 : 1,
            child: Text(label, style: const TextStyle(fontSize: 54))))
        : Row(children: [
            if (letter != null) ...[
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: (state == OptionState.idle ? accent : border)
                      .withAlpha(35),
                  borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text(letter!, style: TextStyle(
                    color: state == OptionState.idle ? accent : border,
                    fontWeight: FontWeight.w900, fontSize: 12)))),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(label, style: TextStyle(color: fg,
                fontSize: 15, fontWeight: FontWeight.w700))),
            if (icon != null) Icon(icon, color: border, size: 20),
          ]);

    return GeoPressable(
      onTap: state == OptionState.idle ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: emoji
            ? const EdgeInsets.all(8)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.6),
          boxShadow: state == OptionState.correct
              ? [BoxShadow(color: Colors.greenAccent.withAlpha(40),
                  blurRadius: 12)]
              : null),
        child: content));
  }
}

/// Pregunta completa: tarjeta con el enunciado + opciones.
class QuizQuestionView extends StatelessWidget {
  final QuizQuestion q;
  final int? picked;
  final Color accent;
  final ValueChanged<int> onPick;
  const QuizQuestionView({
    super.key, required this.q, required this.picked,
    required this.accent, required this.onPick,
  });

  static const _letters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final options = <Widget>[];
    if (q.optionsAreEmoji) {
      for (int r = 0; r < (q.options.length / 2).ceil(); r++) {
        options.add(Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            for (int c = 0; c < 2; c++) ...[
              if (c == 1) const SizedBox(width: 12),
              Expanded(child: r * 2 + c < q.options.length
                  ? AspectRatio(
                      aspectRatio: 1.5,
                      child: OptionTile(
                        label: q.options[r * 2 + c], emoji: true,
                        accent: accent,
                        state: optionStateFor(r * 2 + c, picked, q.correct),
                        onTap: () => onPick(r * 2 + c)))
                  : const SizedBox()),
            ],
          ])));
      }
    } else {
      for (int i = 0; i < q.options.length; i++) {
        options.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OptionTile(
            label: q.options[i], letter: _letters[i], accent: accent,
            state: optionStateFor(i, picked, q.correct),
            onTap: () => onPick(i))));
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GeoCard(
        accent: accent,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(children: [
          Text(q.prompt, textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withAlpha(150),
                  fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (q.silhouette != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SilhouetteView(country: q.silhouette!, color: accent))
          else
            Text(q.subject, textAlign: TextAlign.center,
                style: q.subjectIsEmoji
                    ? const TextStyle(fontSize: 76)
                    : const TextStyle(color: Colors.white, fontSize: 26,
                        fontWeight: FontWeight.w900)),
        ])),
      const SizedBox(height: 16),
      ...options,
      AnimatedOpacity(
        opacity: picked == null ? 0 : 1,
        duration: const Duration(milliseconds: 200),
        child: Text(q.explanation, textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withAlpha(170),
                fontSize: 13, fontWeight: FontWeight.w600))),
    ]);
  }
}

/// Corazones de vidas.
class LivesRow extends StatelessWidget {
  final int lives, max;
  const LivesRow({super.key, required this.lives, required this.max});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(max, (i) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: AnimatedScale(
        scale: i < lives ? 1 : 0.8,
        duration: const Duration(milliseconds: 250),
        child: Icon(
          i < lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: i < lives ? Colors.redAccent : Colors.white24,
          size: 20)))));
}

/// Una cifra del resumen: emoji, valor y etiqueta.
typedef GameStat = (String emoji, String value, String label);

/// Diálogo de fin de partida estilo «sello de pasaporte».
/// Devuelve true si el jugador quiere la revancha.
Future<bool?> showGameOver(
  BuildContext context, {
  required String emoji,
  required String title,
  required String score,
  required String subtitle,
  required Color accent,
  int? record,
  bool newRecord = false,
  List<GameStat> stats = const [],
  Widget? extra,
}) => showGeneralDialog<bool>(
  context: context,
  barrierDismissible: false,
  barrierColor: Colors.black.withAlpha(170),
  transitionDuration: const Duration(milliseconds: 380),
  pageBuilder: (ctx, _, __) => _GameOverCard(
    emoji: emoji, title: title, score: score, subtitle: subtitle,
    accent: accent, record: record, newRecord: newRecord,
    stats: stats, extra: extra),
  transitionBuilder: (ctx, anim, _, child) {
    final t = Curves.easeOutBack.transform(anim.value);
    return Opacity(
      opacity: anim.value,
      child: Transform.scale(scale: 0.85 + 0.15 * t, child: child));
  },
);

class _GameOverCard extends StatelessWidget {
  final String emoji, title, score, subtitle;
  final Color accent;
  final int? record;
  final bool newRecord;
  final List<GameStat> stats;
  final Widget? extra;
  const _GameOverCard({
    required this.emoji, required this.title, required this.score,
    required this.subtitle, required this.accent, required this.record,
    required this.newRecord, required this.stats, required this.extra,
  });

  String _phrase(BuildContext context) {
    final loc = context.read<LanguageProvider>().loc;
    final s = int.tryParse(score.split('/').first) ?? 0;
    if (newRecord) return loc.phraseNewRecord;
    if (record != null && record! > 0 && s >= record! * 0.8) {
      return loc.phraseClose;
    }
    final phrases = loc.randomPhrases;
    return phrases[DateTime.now().second % phrases.length];
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return Center(child: Padding(
    padding: const EdgeInsets.all(22),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Material(
        color: Colors.transparent,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              color: Geo.bgCard,
              border: Border.all(color: accent.withAlpha(150), width: 1.5),
              boxShadow: [
                BoxShadow(color: accent.withAlpha(70), blurRadius: 30),
                BoxShadow(color: Colors.black.withAlpha(150), blurRadius: 20,
                    offset: const Offset(0, 10)),
              ]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min, children: [
                // ── Cabecera de color con el título ──────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 54),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [accent, Color.lerp(accent, Colors.black, 0.55)!],
                    )),
                  child: Column(children: [
                    Text(loc.expeditionSummary, style: TextStyle(
                        color: Colors.white.withAlpha(170), fontSize: 10,
                        fontWeight: FontWeight.w900, letterSpacing: 2)),
                    const SizedBox(height: 6),
                    Text(title, textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 22, fontWeight: FontWeight.w900)),
                  ])),

                // ── Medalla con la puntuación ───────────────────────────
                Transform.translate(
                  offset: const Offset(0, -44),
                  child: Column(children: [
                    Container(
                      width: 112, height: 112,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(colors: [
                          accent, Colors.white, accent, Geo.yellow, accent,
                        ]),
                        boxShadow: [BoxShadow(color: accent.withAlpha(120),
                            blurRadius: 20)]),
                      child: Container(
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Geo.bgDeep),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 22)),
                            FittedBox(child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10),
                              child: Text(score, style: TextStyle(
                                  color: Colors.white, fontSize: 32,
                                  fontWeight: FontWeight.w900, height: 1.1,
                                  shadows: [Shadow(color: accent,
                                      blurRadius: 12)])))),
                          ]))),
                    const SizedBox(height: 8),
                    Text(subtitle, textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white.withAlpha(170),
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ])),

                // ── Cifras, frase y botones ─────────────────────────────
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                    child: Column(children: [
                      if (stats.isNotEmpty) ...[
                        Row(children: [
                          for (int i = 0; i < stats.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: _StatBox(stat: stats[i],
                                accent: accent)),
                          ],
                        ]),
                        const SizedBox(height: 14),
                      ],
                      if (!newRecord && record != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GeoChip.emoji('🏆', loc.yourRecord(record!),
                              Colors.white60)),
                      Text('“${_phrase(context)}”', textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white.withAlpha(150),
                              fontSize: 12.5, fontStyle: FontStyle.italic)),
                      if (extra != null) ...[
                        const SizedBox(height: 14),
                        extra!,
                      ],
                      const SizedBox(height: 18),
                      Row(children: [
                        Expanded(child: _DialogButton(
                          label: loc.exitBtn, icon: Icons.logout_rounded,
                          primary: false, accent: accent,
                          onTap: () => Navigator.pop(context, false))),
                        const SizedBox(width: 10),
                        Expanded(child: _DialogButton(
                          label: loc.rematchBtn, icon: Icons.replay_rounded,
                          primary: true, accent: accent,
                          onTap: () => Navigator.pop(context, true))),
                      ]),
                    ]))),
              ]))),
          ),

          // ── Sello de «nuevo récord» ─────────────────────────────────────
          if (newRecord)
            Positioned(
              top: 70, right: 14,
              child: Transform.rotate(
                angle: -0.28,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Geo.bgDeep.withAlpha(200),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Geo.yellow, width: 2.5)),
                  child: Column(children: [
                    Text(loc.stampNew, style: const TextStyle(
                        color: Geo.yellow,
                        fontSize: 11, fontWeight: FontWeight.w900,
                        letterSpacing: 2, height: 1)),
                    Text(loc.stampRecord, style: const TextStyle(
                        color: Geo.yellow,
                        fontSize: 15, fontWeight: FontWeight.w900,
                        letterSpacing: 1.5, height: 1.1)),
                  ])))),
        ]),
      ),
    ),
  ));
  }
}

class _StatBox extends StatelessWidget {
  final GameStat stat;
  final Color accent;
  const _StatBox({required this.stat, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    decoration: BoxDecoration(
      color: accent.withAlpha(22),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: accent.withAlpha(70))),
    child: Column(children: [
      Text(stat.$1, style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 2),
      FittedBox(child: Text(stat.$2, style: const TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900))),
      Text(stat.$3, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white.withAlpha(130),
              fontSize: 10.5)),
    ]));
}

/// Botón del diálogo: los dos miden exactamente lo mismo.
class _DialogButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final Color accent;
  final VoidCallback onTap;
  const _DialogButton({required this.label, required this.icon,
      required this.primary, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) => GeoPressable(
    onTap: onTap,
    child: Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: primary
            ? LinearGradient(colors: [
                Color.lerp(accent, Colors.white, 0.15)!,
                Color.lerp(accent, Colors.black, 0.25)!,
              ])
            : null,
        color: primary ? null : Colors.white.withAlpha(8),
        border: Border.all(
            color: primary ? Colors.white.withAlpha(60) : Geo.border,
            width: 1.5),
        boxShadow: primary
            ? [BoxShadow(color: accent.withAlpha(100), blurRadius: 14,
                offset: const Offset(0, 5))]
            : null),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: primary ? Colors.white : Colors.white70, size: 20),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(
            color: primary ? Colors.white : Colors.white70,
            fontSize: 15, fontWeight: FontWeight.w900)),
      ])));
}