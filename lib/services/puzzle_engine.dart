import 'dart:typed_data';
import 'package:image/image.dart' as img;

// ─────────────────────────────────────────────────────────────────────────────
// Dificultad fija según el nivel (quintos del total de 100 niveles)
// Niveles  1-20  → 3×3  (9 piezas)
// Niveles 21-40  → 4×4  (16 piezas)
// Niveles 41-60  → 5×5  (25 piezas)
// Niveles 61-80  → 7×7  (49 piezas)
// Niveles 81-100 → 10×10 (100 piezas)
// ─────────────────────────────────────────────────────────────────────────────
class PuzzleEngine {
  Future<List<PuzzlePiece>> splitImage(
    Uint8List inputBytes,
    int rows,
    int cols,
  ) async {
    img.Image? image = img.decodeImage(inputBytes);
    if (image == null) return [];

    final minSide = image.width < image.height ? image.width : image.height;
    final squared = img.copyCrop(
      image,
      x: (image.width - minSide) ~/ 2,
      y: (image.height - minSide) ~/ 2,
      width: minSide,
      height: minSide,
    );

    final base = rows * cols * 10;
    final side = base.clamp(360, 1080);
    final exactSide = (side ~/ rows) * rows;
    final resized = img.copyResize(squared, width: exactSide, height: exactSide);

    final cellW = resized.width ~/ cols;
    final cellH = resized.height ~/ rows;
    final fracW = 1.0 / cols;
    final fracH = 1.0 / rows;

    final pieces = <PuzzlePiece>[];
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final cropped = img.copyCrop(
          resized,
          x: col * cellW,
          y: row * cellH,
          width: cellW,
          height: cellH,
        );
        pieces.add(PuzzlePiece(
          bytes: Uint8List.fromList(img.encodeJpg(cropped, quality: 90)),
          correctRow: row,
          correctCol: col,
          srcX: col * fracW,
          srcY: row * fracH,
          srcW: fracW,
          srcH: fracH,
          currentRow: -1,
          currentCol: -1,
        ));
      }
    }
    pieces.shuffle();
    return pieces;
  }

  /// Grid fijo según el nivel (quintos de 100 niveles)
  static (int rows, int cols) getDifficulty(int level) {
    if (level <= 20)  return (3, 3);
    if (level <= 40)  return (4, 4);
    if (level <= 60)  return (5, 5);
    if (level <= 80)  return (7, 7);
    return (10, 10);
  }

  static String getDifficultyName(int level) {
    if (level <= 20)  return 'Fácil';
    if (level <= 40)  return 'Normal';
    if (level <= 60)  return 'Medio';
    if (level <= 80)  return 'Difícil';
    return 'Experto';
  }

  /// Calcula estrellas (1–5) según movimientos realizados vs mínimo teórico.
  ///
  /// El mínimo teórico = número de piezas (colocar cada pieza 1 vez).
  /// Los umbrales escalan según la dificultad del nivel:
  ///   - 5 estrellas: ≤ minMoves × 1.0  (perfecto)
  ///   - 4 estrellas: ≤ minMoves × 1.3
  ///   - 3 estrellas: ≤ minMoves × 1.7
  ///   - 2 estrellas: ≤ minMoves × 2.5
  ///   - 1 estrella:  > lo anterior
  static int calculateStars(int level, int moves) {
    final (r, c) = getDifficulty(level);
    final pieces = r * c;
    // El mínimo ideal es colocar cada pieza exactamente una vez
    final min = pieces.toDouble();

    if (moves <= min * 1.0)  return 5;
    if (moves <= min * 1.3)  return 4;
    if (moves <= min * 1.7)  return 3;
    if (moves <= min * 2.5)  return 2;
    return 1;
  }

  /// Etiqueta de valoración según estrellas
  static String starsLabel(int stars) {
    switch (stars) {
      case 5: return '¡Perfecto!';
      case 4: return '¡Excelente!';
      case 3: return '¡Bien!';
      case 2: return 'Completado';
      default: return 'Conseguido';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Modelo de pieza
// ─────────────────────────────────────────────────────────────────────────────
class PuzzlePiece {
  final Uint8List bytes;
  final int correctRow;
  final int correctCol;
  final double srcX, srcY, srcW, srcH;
  int currentRow;
  int currentCol;
  bool isPlaced;

  PuzzlePiece({
    required this.bytes,
    required this.correctRow,
    required this.correctCol,
    required this.srcX,
    required this.srcY,
    required this.srcW,
    required this.srcH,
    required this.currentRow,
    required this.currentCol,
    this.isPlaced = false,
  });

  bool get isCorrect => currentRow == correctRow && currentCol == correctCol;
}