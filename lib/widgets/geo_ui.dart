import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  GeoUI — piezas visuales comunes de GeoBrain
//  Estilo "carta de expedición": azul marino, cuadrícula de coordenadas,
//  curvas de nivel y rosa de los vientos.
// ─────────────────────────────────────────────────────────────────────────────
class Geo {
  static const bgDeep  = Color(0xFF07101E);
  static const bgCard  = Color(0xFF0D1C2E);
  static const bgInput = Color(0xFF112240);
  static const border  = Color(0xFF1A3A5C);
  static const accent  = Color(0xFF1A7FD4);
  static const accentL = Color(0xFF42A5F5);
  static const accentD = Color(0xFF0D5EA0);
  static const yellow  = Color(0xFFFFC107);
  static const green   = Color(0xFF3DAA4A);
  static const purple  = Color(0xFF6C3CE1);
}

// ── Fondo de carta náutica ───────────────────────────────────────────────────
class GeoBackground extends StatelessWidget {
  final Widget child;
  final Color accent;
  final bool showCompass;
  const GeoBackground({
    super.key,
    required this.child,
    this.accent = Geo.accent,
    this.showCompass = true,
  });

  @override
  Widget build(BuildContext context) => Stack(children: [
    Positioned.fill(child: RepaintBoundary(child: CustomPaint(
        painter: _ChartPainter(accent, showCompass)))),
    Positioned.fill(child: child),
  ]);
}

class _ChartPainter extends CustomPainter {
  final Color accent;
  final bool compass;
  const _ChartPainter(this.accent, this.compass);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    canvas.drawRect(rect, Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF07101E), Color(0xFF0A1830), Color(0xFF07101E)],
      ).createShader(rect));

    // Halo de color de la sección
    canvas.drawCircle(Offset(w * 0.15, h * 0.05), w * 0.7, Paint()
      ..shader = RadialGradient(colors: [
        accent.withAlpha(28), Colors.transparent,
      ]).createShader(Rect.fromCircle(
          center: Offset(w * 0.15, h * 0.05), radius: w * 0.7)));

    // Cuadrícula de coordenadas
    const step = 56.0;
    final grid = Paint()
      ..color = Colors.white.withAlpha(7)
      ..strokeWidth = 0.6;
    for (double x = 0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    final cross = Paint()
      ..color = Colors.white.withAlpha(16)
      ..strokeWidth = 1;
    for (double x = step; x < w; x += step * 3) {
      for (double y = step; y < h; y += step * 3) {
        canvas.drawLine(Offset(x - 4, y), Offset(x + 4, y), cross);
        canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), cross);
      }
    }

    // Curvas de nivel
    final rng = math.Random(23);
    for (int i = 0; i < 5; i++) {
      final c = Offset(rng.nextDouble() * w, rng.nextDouble() * h);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(rng.nextDouble() * math.pi);
      for (int k = 1; k <= 4; k++) {
        final rx = 24.0 + k * 22;
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: rx * 2, height: rx * 1.2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = (k.isEven ? accent : Colors.white).withAlpha(16 - k * 3));
      }
      canvas.restore();
    }

    // Estrellas
    final sr = math.Random(3);
    final dot = Paint();
    for (int i = 0; i < 70; i++) {
      dot.color = Colors.white.withAlpha(30 + sr.nextInt(70));
      canvas.drawCircle(Offset(sr.nextDouble() * w, sr.nextDouble() * h),
          0.4 + sr.nextDouble() * 1.1, dot);
    }

    if (compass) _paintCompass(canvas, Offset(w - 46, h - 70), 60);
  }

  void _paintCompass(Canvas canvas, Offset c, double r) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withAlpha(22);
    canvas.drawCircle(c, r, line);
    canvas.drawCircle(c, r * 0.72, line);
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final inner = i.isEven ? r * 0.72 : r * 0.86;
      canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * inner,
          c + Offset(math.cos(a), math.sin(a)) * r, line);
    }
    final fill = Paint()..color = accent.withAlpha(30);
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2 - math.pi / 2;
      final tip  = c + Offset(math.cos(a), math.sin(a)) * r * 0.95;
      final left = c + Offset(math.cos(a - math.pi / 2),
          math.sin(a - math.pi / 2)) * r * 0.14;
      final right = c + Offset(math.cos(a + math.pi / 2),
          math.sin(a + math.pi / 2)) * r * 0.14;
      canvas.drawPath(Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(), fill);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter o) =>
      o.accent != accent || o.compass != compass;
}

// ── Efecto de pulsación (escala al tocar) ────────────────────────────────────
class GeoPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const GeoPressable({super.key, required this.child, this.onTap});
  @override State<GeoPressable> createState() => _GeoPressableState();
}

class _GeoPressableState extends State<GeoPressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown:   widget.onTap == null ? null : (_) => setState(() => _down = true),
    onTapCancel: () => setState(() => _down = false),
    onTapUp:     widget.onTap == null ? null : (_) {
      setState(() => _down = false);
      widget.onTap!();
    },
    child: AnimatedScale(
      scale: _down ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      child: widget.child));
}

// ── Botón circular ───────────────────────────────────────────────────────────
class GeoIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double size;
  final String? tooltip;
  const GeoIconButton({
    super.key, required this.icon, required this.onTap,
    this.color = Colors.white70, this.size = 40, this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = GeoPressable(
      onTap: onTap,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Geo.bgCard,
          border: Border.all(color: Geo.border, width: 1.5),
          boxShadow: [BoxShadow(
              color: Colors.black.withAlpha(90), blurRadius: 8)]),
        child: Icon(icon, color: color, size: size * 0.46)));
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

// ── Cabecera de pantalla ─────────────────────────────────────────────────────
class GeoHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? emoji;
  final IconData? icon;   // alternativa al emoji
  final Color accent;
  final List<Widget> actions;
  final bool showBack;
  const GeoHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.emoji,
    this.icon,
    this.accent = Geo.accentL,
    this.actions = const [],
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
    child: Row(children: [
      if (showBack) ...[
        GeoIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.maybePop(context)),
        const SizedBox(width: 12),
      ],
      if (emoji != null || icon != null) ...[
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
                colors: [accent.withAlpha(70), accent.withAlpha(25)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: accent.withAlpha(120))),
          child: Center(child: icon != null
              ? Icon(icon, color: Colors.white, size: 22)
              : Text(emoji!, style: const TextStyle(fontSize: 22)))),
        const SizedBox(width: 10),
      ],
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white,
                  fontSize: 19, fontWeight: FontWeight.w900)),
          if (subtitle != null)
            Text(subtitle!,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: accent,
                    fontSize: 11, fontWeight: FontWeight.w700)),
        ])),
      ...actions,
    ]),
  );
}

// ── Chip de estadística (monedas, lupas, récords…) ───────────────────────────
class GeoChip extends StatelessWidget {
  final Widget leading;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const GeoChip({
    super.key, required this.leading, required this.label,
    required this.color, this.onTap,
  });

  factory GeoChip.emoji(String emoji, String label, Color color,
      {VoidCallback? onTap}) => GeoChip(
    leading: Text(emoji, style: const TextStyle(fontSize: 13)),
    label: label, color: color, onTap: onTap);

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        leading,
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color,
            fontSize: 12.5, fontWeight: FontWeight.w900)),
      ]));
    return onTap == null ? chip : GeoPressable(onTap: onTap, child: chip);
  }
}

// ── Título de sección ────────────────────────────────────────────────────────
class GeoSectionTitle extends StatelessWidget {
  final String label;
  final Color color;
  final Widget? trailing;
  const GeoSectionTitle(this.label,
      {super.key, this.color = Geo.accentL, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
    child: Row(children: [
      Container(width: 14, height: 2, color: color),
      const SizedBox(width: 8),
      Text(label.toUpperCase(), style: TextStyle(color: color,
          fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
      const SizedBox(width: 8),
      Expanded(child: Container(height: 1, color: color.withAlpha(40))),
      if (trailing != null) ...[const SizedBox(width: 8), trailing!],
    ]),
  );
}

// ── Tarjeta base ─────────────────────────────────────────────────────────────
class GeoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accent;
  final VoidCallback? onTap;
  const GeoCard({
    super.key, required this.child,
    this.padding = const EdgeInsets.all(16),
    this.accent, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Geo.bgCard.withAlpha(235),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: accent?.withAlpha(90) ?? Geo.border, width: 1.3),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(90),
              blurRadius: 14, offset: const Offset(0, 6)),
          if (accent != null)
            BoxShadow(color: accent!.withAlpha(25), blurRadius: 18),
        ]),
      child: child);
    return onTap == null ? card : GeoPressable(onTap: onTap, child: card);
  }
}

// ── Botón principal con degradado ────────────────────────────────────────────
class GeoButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final bool loading;
  final double height;
  const GeoButton({
    super.key, required this.label, required this.onPressed,
    this.icon,
    this.colors = const [Geo.accentL, Geo.accent, Geo.accentD],
    this.loading = false, this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return GeoPressable(
      onTap: enabled ? onPressed : null,
      child: Opacity(
        opacity: enabled || loading ? 1 : 0.5,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(colors: colors,
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: Colors.white.withAlpha(50)),
            boxShadow: [BoxShadow(color: colors[colors.length ~/ 2]
                .withAlpha(110), blurRadius: 16, offset: const Offset(0, 5))]),
          child: Center(child: loading
              ? const SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: const TextStyle(color: Colors.white,
                      fontSize: 15, fontWeight: FontWeight.w900)),
                ])))));
  }
}

// ── Aparición escalonada (fade + slide) ──────────────────────────────────────
class GeoAppear extends StatelessWidget {
  final Widget child;
  final int index;
  const GeoAppear({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 420 + index * 90),
    curve: Curves.easeOutCubic,
    builder: (_, v, c) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: c)),
    child: child);
}