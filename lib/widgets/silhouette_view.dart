import 'package:flutter/material.dart';
import '../data/silhouettes_data.dart';

/// Dibuja la silueta de un país con un brillo del color indicado.
class SilhouetteView extends StatelessWidget {
  final String country;
  final Color color;
  const SilhouetteView({super.key, required this.country, required this.color});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(painter: _SilhouettePainter(
        kSilhouettes[country] ?? const [], color)));
}

class _SilhouettePainter extends CustomPainter {
  final List<List<int>> rings;
  final Color color;
  const _SilhouettePainter(this.rings, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (rings.isEmpty) return;
    final s = size.shortestSide / 1000;
    final dx = (size.width  - 1000 * s) / 2;
    final dy = (size.height - 1000 * s) / 2;

    final path = Path();
    for (final r in rings) {
      if (r.length < 6) continue;
      final pts = <Offset>[
        for (int i = 0; i + 1 < r.length; i += 2)
          Offset(dx + r[i] * s, dy + r[i + 1] * s),
      ];
      path.addPolygon(pts, true);
    }
    final bounds = path.getBounds();

    // Halo
    canvas.drawPath(path, Paint()
      ..color = color.withAlpha(110)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    // Relleno con degradado
    canvas.drawPath(path, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color.lerp(color, Colors.white, 0.35)!, color,
                 Color.lerp(color, Colors.black, 0.35)!],
      ).createShader(bounds));
    // Borde
    canvas.drawPath(path, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withAlpha(170));
  }

  @override
  bool shouldRepaint(_SilhouettePainter o) =>
      o.rings != rings || o.color != color;
}