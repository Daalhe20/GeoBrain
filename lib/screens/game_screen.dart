import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as image_lib;
import 'package:image_picker/image_picker.dart';
import '../models/game_category.dart';
import 'package:provider/provider.dart';
import '../services/app_localizations.dart';
import '../services/app_localizations_extra.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../services/puzzle_engine.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep   = Color(0xFF07101E);
const _kBgCard   = Color(0xFF0D1C2E);
const _kBgPanel  = Color(0xFF060F1A);
const _kBgName   = Color(0xFF091525);
const _kBorder   = Color(0xFF1A3A5C);
const _kAccent   = Color(0xFF1A7FD4);
const _kAccentD  = Color(0xFF0D5EA0);
const _kYellow   = Color(0xFFFFC107);
const _kYellowD  = Color(0xFFFFA000);
const _kChatBlue = Color(0xFF42A5F5);
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// Conectores
// ─────────────────────────────────────────────────────────────────────────────
class _PuzzleConnectors {
  final int rows, cols;
  final List<List<int>> hConn, vConn;
  _PuzzleConnectors({required this.rows, required this.cols, required int seed})
      : hConn = _gen(rows - 1, cols, seed),
        vConn = _gen(rows, cols - 1, seed + 999);
  static List<List<int>> _gen(int r, int c, int seed) {
    final rng = math.Random(seed);
    return List.generate(
        r, (_) => List.generate(c, (_) => rng.nextBool() ? 1 : -1));
  }
  List<int> connFor(int row, int col) => [
    row == 0      ? 0 :  hConn[row-1][col],
    col == cols-1 ? 0 : -vConn[row][col],
    row == rows-1 ? 0 : -hConn[row][col],
    col == 0      ? 0 :  vConn[row][col-1],
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Path con Bézier
// ─────────────────────────────────────────────────────────────────────────────
Path buildPuzzlePath(Size size, List<int> conn, {double nubRatio = 0.28}) {
  final w = size.width; final h = size.height;
  final nW = w * nubRatio; final nH = h * nubRatio;
  final path = Path()..moveTo(0, 0);
  if (conn[0] == 0) { path.lineTo(w, 0); }
  else { final d=conn[0]; path.lineTo(w*.35,0); path.cubicTo(w*.35,-d*nH*.4,w*.5-nW*.5,-d*nH,w*.5,-d*nH); path.cubicTo(w*.5+nW*.5,-d*nH,w*.65,-d*nH*.4,w*.65,0); path.lineTo(w,0); }
  if (conn[1] == 0) { path.lineTo(w, h); }
  else { final d=conn[1]; path.lineTo(w,h*.35); path.cubicTo(w+d*nW*.4,h*.35,w+d*nW,h*.5-nH*.5,w+d*nW,h*.5); path.cubicTo(w+d*nW,h*.5+nH*.5,w+d*nW*.4,h*.65,w,h*.65); path.lineTo(w,h); }
  if (conn[2] == 0) { path.lineTo(0, h); }
  else { final d=conn[2]; path.lineTo(w*.65,h); path.cubicTo(w*.65,h+d*nH*.4,w*.5+nW*.5,h+d*nH,w*.5,h+d*nH); path.cubicTo(w*.5-nW*.5,h+d*nH,w*.35,h+d*nH*.4,w*.35,h); path.lineTo(0,h); }
  if (conn[3] == 0) { path.lineTo(0, 0); }
  else { final d=conn[3]; path.lineTo(0,h*.65); path.cubicTo(-d*nW*.4,h*.65,-d*nW,h*.5+nH*.5,-d*nW,h*.5); path.cubicTo(-d*nW,h*.5-nH*.5,-d*nW*.4,h*.35,0,h*.35); path.lineTo(0,0); }
  path.close();
  return path;
}

// ─────────────────────────────────────────────────────────────────────────────
// Painter
// ─────────────────────────────────────────────────────────────────────────────
class _PiecePainter extends CustomPainter {
  final ui.Image fullImage;
  final List<int> conn;
  final double srcX, srcY, srcW, srcH, pad;
  final Color borderColor;
  final double strokeW;
  const _PiecePainter({
    required this.fullImage, required this.conn,
    required this.srcX, required this.srcY,
    required this.srcW, required this.srcH,
    required this.pad, required this.borderColor, required this.strokeW,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width - pad*2;
    final cellH = size.height - pad*2;
    canvas.save();
    canvas.translate(pad, pad);
    final path = buildPuzzlePath(Size(cellW, cellH), conn);
    canvas.drawShadow(path, Colors.black.withAlpha(140), 5, false);
    canvas.save();
    canvas.clipPath(path);
    final iw = fullImage.width.toDouble();
    final ih = fullImage.height.toDouble();
    const nub = 0.28;
    final exPx = srcW * nub * iw;
    final eyPx = srcH * nub * ih;
    final rawL = srcX * iw - exPx;
    final rawT = srcY * ih - eyPx;
    final rawW = srcW * iw + exPx * 2;
    final rawH = srcH * ih + eyPx * 2;
    final clampL = rawL.clamp(0.0, iw);
    final clampT = rawT.clamp(0.0, ih);
    final clampR = (rawL + rawW).clamp(0.0, iw);
    final clampB = (rawT + rawH).clamp(0.0, ih);
    final srcRect = Rect.fromLTRB(clampL, clampT, clampR, clampB);
    final dstL = -cellW * nub;
    final dstT = -cellH * nub;
    final dstW = cellW + cellW * nub * 2;
    final dstH = cellH + cellH * nub * 2;
    final scaleX = dstW / rawW;
    final scaleY = dstH / rawH;
    final adjL = dstL + (clampL - rawL) * scaleX;
    final adjT = dstT + (clampT - rawT) * scaleY;
    final adjW = (clampR - clampL) * scaleX;
    final adjH = (clampB - clampT) * scaleY;
    final dstRect = Rect.fromLTWH(adjL, adjT, adjW, adjH);
    canvas.drawImageRect(fullImage, srcRect, dstRect, Paint());
    canvas.restore();
    canvas.drawPath(path, Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PiecePainter o) =>
      o.borderColor != borderColor || o.strokeW != strokeW;
}

class _PieceWidget extends StatelessWidget {
  final ui.Image fullImage;
  final List<int> conn;
  final double srcX, srcY, srcW, srcH, pad;
  final Color borderColor;
  final double strokeW;
  const _PieceWidget({
    required this.fullImage, required this.conn,
    required this.srcX, required this.srcY,
    required this.srcW, required this.srcH,
    required this.pad, required this.borderColor, required this.strokeW,
    super.key,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PiecePainter(
      fullImage: fullImage, conn: conn,
      srcX: srcX, srcY: srcY, srcW: srcW, srcH: srcH,
      pad: pad, borderColor: borderColor, strokeW: strokeW,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Procesamiento en isolate
// ─────────────────────────────────────────────────────────────────────────────
class _ProcessParams {
  final Uint8List bytes;
  final int rows, cols;
  const _ProcessParams(this.bytes, this.rows, this.cols);
}

class _ProcessResult {
  final Uint8List squareJpeg;
  final List<_PieceMeta> pieces;
  const _ProcessResult(this.squareJpeg, this.pieces);
}

class _PieceMeta {
  final int correctRow, correctCol;
  final double srcX, srcY, srcW, srcH;
  const _PieceMeta(this.correctRow, this.correctCol,
      this.srcX, this.srcY, this.srcW, this.srcH);
}

_ProcessResult _processIsolate(_ProcessParams p) {
  // Si la imagen no se puede decodificar (formato no soportado o archivo
  // dañado) devolvemos un resultado vacío y el llamador lanza un error claro.
  final image = image_lib.decodeImage(p.bytes);
  if (image == null) return _ProcessResult(Uint8List(0), const []);
  final m = image.width < image.height ? image.width : image.height;
  final sq = image_lib.copyCrop(image,
    x: (image.width - m) ~/ 2, y: (image.height - m) ~/ 2,
    width: m, height: m);
  final resized = image_lib.copyResize(sq, width: 720, height: 720);
  final jpeg = Uint8List.fromList(image_lib.encodeJpg(resized, quality: 92));
  final fracW = 1.0 / p.cols;
  final fracH = 1.0 / p.rows;
  final pieces = <_PieceMeta>[];
  for (int row = 0; row < p.rows; row++) {
    for (int col = 0; col < p.cols; col++) {
      pieces.add(
          _PieceMeta(row, col, col * fracW, row * fracH, fracW, fracH));
    }
  }
  pieces.shuffle();
  return _ProcessResult(jpeg, pieces);
}

/// Detecta el formato REAL de un archivo mirando sus primeros bytes
/// (la extensión .jpg no garantiza que sea un JPEG).
String detectImageFormat(Uint8List b) {
  bool at(List<int> sig, [int off = 0]) {
    if (b.length < off + sig.length) return false;
    for (int i = 0; i < sig.length; i++) {
      if (b[off + i] != sig[i]) return false;
    }
    return true;
  }
  if (b.isEmpty) return 'archivo vacío';
  if (at([0xFF, 0xD8, 0xFF])) return 'JPEG';
  if (at([0x89, 0x50, 0x4E, 0x47])) return 'PNG';
  if (at([0x47, 0x49, 0x46])) return 'GIF';
  if (at([0x42, 0x4D])) return 'BMP';
  if (at([0x52, 0x49, 0x46, 0x46]) && at([0x57, 0x45, 0x42, 0x50], 8)) {
    return 'WebP';
  }
  if (at([0x66, 0x74, 0x79, 0x70], 4) && b.length >= 12) {
    final brand = String.fromCharCodes(b.sublist(8, 12));
    if (brand.startsWith('avi')) return 'AVIF';
    if (brand.startsWith('hei') || brand.startsWith('mif')) return 'HEIC';
    return 'contenedor ISO ($brand)';
  }
  if (at('version https://git-lfs'.codeUnits)) return 'puntero de Git LFS';
  if (at([0x3C])) return 'HTML/texto (descarga fallida)';
  return 'desconocido';
}

/// Segundo intento: decodifica con el motor de la plataforma (navegador,
/// Android, iOS…) y lo convierte a PNG para que lo procese package:image.
Future<Uint8List> _reencodeWithEngine(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final data  = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  if (data == null) throw Exception('No se pudo convertir la imagen');
  return data.buffer.asUint8List();
}

Future<ui.Image> _decodeToUiImage(Uint8List jpeg) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(jpeg);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final codec = await descriptor.instantiateCodec();
  final frame = await codec.getNextFrame();
  buffer.dispose();
  return frame.image;
}

class _DragData {
  final bool fromQueue;
  final int index;
  const _DragData({required this.fromQueue, required this.index});
}

// ─────────────────────────────────────────────────────────────────────────────
// GameScreen
// ─────────────────────────────────────────────────────────────────────────────
class GameScreen extends StatefulWidget {
  final int level;
  final GameCategory category;
  const GameScreen(
      {super.key, required this.level, required this.category});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final _picker = ImagePicker();
  final _auth   = AuthService();

  ui.Image?  _uiImage;
  Uint8List? _squareJpeg;

  late List<int?> _board;
  late List<PuzzlePiece> _allPieces;
  late _PuzzleConnectors _connectors;
  late List<int> _queue;

  int?  _activePieceIdx;
  bool  _activeIsFromBoard = false;
  int?  _activeBoardOrigin;

  bool    _loading = false;
  String? _errorMsg;
  int     _magnifiers = 0;
  bool    _magnifierUsed = false;
  int     _moves = 0;
  late int _rows, _cols;

  late AnimationController _pieceAnim;
  late Animation<double>   _pieceScale;

  @override
  void initState() {
    super.initState();
    _pieceAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _pieceScale =
        CurvedAnimation(parent: _pieceAnim, curve: Curves.elasticOut);
    _initLevel();
    _loadMagnifiers();

    // Las categorías que no son galería cargan su imagen automáticamente
    if (widget.category != GameCategory.gallery) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadLevelImage());
    }
  }

  @override
  void dispose() {
    _pieceAnim.dispose();
    _uiImage?.dispose();
    super.dispose();
  }

  void _initLevel() {
    final (r, c) = PuzzleEngine.getDifficulty(widget.level);
    _rows = r; _cols = c;
    _board     = List.filled(r * c, null);
    _allPieces = []; _queue = [];
    _activePieceIdx = null;
    _activeIsFromBoard = false;
    _activeBoardOrigin = null;
    _moves = 0; _uiImage = null; _squareJpeg = null;
    _connectors =
        _PuzzleConnectors(rows: r, cols: c, seed: widget.level * 13);
  }

  Future<void> _processBytes(Uint8List rawBytes) async {
    final result = kIsWeb
        ? _processIsolate(_ProcessParams(rawBytes, _rows, _cols))
        : await compute(
            _processIsolate, _ProcessParams(rawBytes, _rows, _cols));
    if (result.pieces.isEmpty || result.squareJpeg.isEmpty) {
      throw Exception(_l.invalidImage);
    }
    final uiImg = await _decodeToUiImage(result.squareJpeg);
    final pieces = result.pieces.map((m) => PuzzlePiece(
      bytes: Uint8List(0),
      correctRow: m.correctRow, correctCol: m.correctCol,
      srcX: m.srcX, srcY: m.srcY, srcW: m.srcW, srcH: m.srcH,
      currentRow: -1, currentCol: -1,
    )).toList();
    if (!mounted) { uiImg.dispose(); return; }
    setState(() {
      _uiImage?.dispose();
      _uiImage       = uiImg;
      _squareJpeg    = result.squareJpeg;
      _allPieces     = pieces;
      _queue         = List.generate(pieces.length, (i) => i);
      _board         = List.filled(_rows * _cols, null);
      _loading       = false;
      _moves         = 0;
      _activePieceIdx    = null;
      _activeIsFromBoard = false;
    });
    _advanceQueue();
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200, maxHeight: 1200, imageQuality: 90);
    if (file == null) return;
    setState(() => _loading = true);
    try {
      await _processBytes(await file.readAsBytes());
    } catch (e) {
      if (mounted) setState(() { _loading = false; _errorMsg = e.toString(); });
    }
  }

  Future<void> _loadMagnifiers() async {
    final data = await _auth.getUserData();
    if (!mounted) return;
    setState(() => _magnifiers = (data['magnifiers'] as int?) ?? 0);
  }

  Future<void> _useMagnifier() async {
    if (_magnifiers <= 0 || _magnifierUsed) return;
    final emptySlots = <int>[];
    for (int i = 0; i < _board.length; i++) {
      if (_board[i] == null) emptySlots.add(i);
    }
    if (emptySlots.isEmpty) return;

    int? targetSlot;
    int? targetPiece;
    outer:
    for (final slot in emptySlots) {
      final slotRow = slot ~/ _cols;
      final slotCol = slot % _cols;
      for (int pi = 0; pi < _allPieces.length; pi++) {
        final p = _allPieces[pi];
        if (!p.isPlaced &&
            p.correctRow == slotRow && p.correctCol == slotCol) {
          targetSlot  = slot;
          targetPiece = pi;
          break outer;
        }
      }
    }
    if (targetSlot == null || targetPiece == null) return;

    setState(() => _magnifierUsed = true);
    final ok = await _auth.useMagnifier();
    if (!ok) { setState(() => _magnifierUsed = false); return; }

    final wasActive =
        _activePieceIdx == targetPiece && !_activeIsFromBoard;

    setState(() {
      _board[targetSlot!]               = targetPiece;
      _allPieces[targetPiece!].isPlaced  = true;
      _allPieces[targetPiece].currentRow = targetSlot ~/ _cols;
      _allPieces[targetPiece].currentCol = targetSlot % _cols;
      _queue.remove(targetPiece);
      if (wasActive) {
        _activePieceIdx    = null;
        _activeIsFromBoard = false;
        _activeBoardOrigin = null;
      }
      _magnifiers--;
      _magnifierUsed = false;
    });

    if (_activePieceIdx == null &&
        !_activeIsFromBoard && _queue.isNotEmpty) {
      _advanceQueue();
    }
    _pieceAnim.forward(from: 0);

    if (_board.every((v) => v != null)) {
      await Future.delayed(const Duration(milliseconds: 300));
      _onPuzzleSolved();
    }
  }

  /// Carga la imagen del nivel.
  /// 1) Asset local `assets/images/<nivel>.jpg` (con package:image y, si falla,
  ///    con el decodificador de la plataforma).
  /// 2) Si no se puede leer, descarga la foto del animal desde Wikipedia.
  Future<void> _loadLevelImage() async {
    if (!mounted) return;
    setState(() { _loading = true; _errorMsg = null; });

    final assetPath = 'assets/images/${widget.level}.jpg';
    Uint8List? assetBytes;
    String? assetProblem;
    try {
      assetBytes = (await rootBundle.load(assetPath)).buffer.asUint8List();
      try {
        await _processBytes(assetBytes);
      } catch (_) {
        await _processBytes(await _reencodeWithEngine(assetBytes));
      }
      return;
    } catch (e) {
      assetProblem = assetBytes == null
          ? '$assetPath no existe en el proyecto'
          : '$assetPath es en realidad ${detectImageFormat(assetBytes)}'
            ' (${assetBytes.length} bytes), no un JPG válido';
      debugPrint('⚠️ $assetProblem → $e');
    }

    try {
      final bytes = await _downloadWikiImage();
      await _processBytes(bytes);
      // Solo en modo debug: avisa al desarrollador de qué archivo falla.
      if (kDebugMode && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('$assetProblem. ${_l.usingWikiPhoto}'),
          backgroundColor: Colors.orange[900],
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6)));
      }
    } catch (e) {
      debugPrint('ERROR cargando nivel ${widget.level}: $e');
      if (!mounted) return;
      setState(() {
        _loading  = false;
        _errorMsg = '${_l.imageLoadError(widget.level)}\n$assetProblem';
      });
    }
  }

  /// Descarga la foto del nivel desde Wikipedia (solo categorías con foto).
  Future<Uint8List> _downloadWikiImage() async {
    final apiUrl = CategoryPhotos.getPhotoUrl(widget.category, widget.level);
    if (apiUrl == null) throw Exception('Sin imagen alternativa');

    final headers = kIsWeb
        ? const <String, String>{}
        : const {'User-Agent': 'GeoBrain/1.0 (app educativa)'};

    final res = await http.get(Uri.parse(apiUrl), headers: headers);
    if (res.statusCode != 200) {
      throw Exception('Wikipedia respondió ${res.statusCode}');
    }
    final data  = jsonDecode(res.body) as Map<String, dynamic>;
    final thumb = (data['thumbnail'] as Map?)?['source'] as String?;
    final orig  = (data['originalimage'] as Map?)?['source'] as String?;

    final candidates = <String>[
      if (thumb != null) thumb.replaceFirst(RegExp(r'/\d+px-'), '/960px-'),
      if (thumb != null) thumb,
      if (orig != null) orig,
    ];
    for (final url in candidates) {
      try {
        final r = await http.get(Uri.parse(url), headers: headers);
        if (r.statusCode == 200 && r.bodyBytes.isNotEmpty) return r.bodyBytes;
      } catch (_) {/* probamos la siguiente */}
    }
    throw Exception('No se pudo descargar la imagen');
  }

  void _advanceQueue() {
    if (_queue.isEmpty) { setState(() => _activePieceIdx = null); return; }
    setState(() {
      _activePieceIdx    = _queue.removeAt(0);
      _activeIsFromBoard = false;
      _activeBoardOrigin = null;
    });
    _pieceAnim.forward(from: 0);
  }

  void _placeActiveOnCell(int boardIdx) {
    if (_activePieceIdx == null) return;
    setState(() {
      if (_board[boardIdx] != null) {
        final displaced = _board[boardIdx]!;
        _allPieces[displaced].isPlaced   = false;
        _allPieces[displaced].currentRow = -1;
        _allPieces[displaced].currentCol = -1;
        _queue.insert(0, displaced);
      }
      if (_activeIsFromBoard && _activeBoardOrigin != null) {
        _board[_activeBoardOrigin!] = null;
      }
      final p = _allPieces[_activePieceIdx!];
      _board[boardIdx] = _activePieceIdx;
      p.currentRow = boardIdx ~/ _cols;
      p.currentCol = boardIdx % _cols;
      p.isPlaced   = true;
      _moves++;
      _activePieceIdx    = null;
      _activeIsFromBoard = false;
      _activeBoardOrigin = null;
    });
    _checkSolved();
  }

  void _moveBoardToBoard(int fromIdx, int toIdx) {
    if (fromIdx == toIdx) return;
    setState(() {
      final movingAi = _board[fromIdx]!;
      final moving   = _allPieces[movingAi];
      if (_board[toIdx] != null) {
        final targetAi = _board[toIdx]!;
        final target   = _allPieces[targetAi];
        _board[fromIdx] = targetAi;
        target.currentRow = fromIdx ~/ _cols;
        target.currentCol = fromIdx % _cols;
        _board[toIdx]   = movingAi;
        moving.currentRow = toIdx ~/ _cols;
        moving.currentCol = toIdx % _cols;
      } else {
        _board[toIdx] = movingAi; _board[fromIdx] = null;
        moving.currentRow = toIdx ~/ _cols;
        moving.currentCol = toIdx % _cols;
      }
      _moves++;
    });
    _checkSolved();
  }

  void _pickFromBoard(int boardIdx) {
    if (_activePieceIdx != null) return;
    setState(() {
      _activePieceIdx    = _board[boardIdx];
      _activeIsFromBoard = true;
      _activeBoardOrigin = boardIdx;
    });
    _pieceAnim.forward(from: 0);
  }

  void _cancelPickFromBoard() => setState(() {
    _activePieceIdx    = null;
    _activeIsFromBoard = false;
    _activeBoardOrigin = null;
  });

  void _onCellTap(int idx) {
    if (_activePieceIdx != null) {
      _placeActiveOnCell(idx);
    } else if (_board[idx] != null) {
      _pickFromBoard(idx);
    }
  }

  void _checkSolved() {
    for (int i = 0; i < _board.length; i++) {
      if (_board[i] == null) return;
      final p = _allPieces[_board[i]!];
      if (p.correctRow != i ~/ _cols || p.correctCol != i % _cols) return;
    }
    _onPuzzleSolved();
  }

  Future<void> _onPuzzleSolved() async {
    final stars  = PuzzleEngine.calculateStars(widget.level, _moves);
    final reward = await _auth.completeLevel(widget.level, stars,
        category: widget.category);
    if (!mounted) return;
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => _SolvedDialog(
        level: widget.level, moves: _moves,
        rows: _rows, cols: _cols,
        starsEarned: stars, category: widget.category,
        imageBytes: _squareJpeg,
        reward: reward,
        onMap:    () { Navigator.pop(context); Navigator.pop(context); },
        onReplay: () { Navigator.pop(context); _resetBoard(); },
        // Cierra el diálogo y vuelve al mapa indicando el nivel siguiente;
        // el mapa lo abre automáticamente.
        onNext: widget.level < 100
            ? () {
                Navigator.pop(context);
                Navigator.pop(context, widget.level + 1);
              }
            : null,
      ),
    );
  }

  /// Pide confirmación antes de reiniciar (solo si ya se ha movido algo).
  Future<void> _confirmReset() async {
    final placed = _board.where((b) => b != null).length;
    if (_moves == 0 && placed == 0) { _resetBoard(); return; }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _kBgCard,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _kBorder, width: 1.5)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54, height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withAlpha(25),
                border: Border.all(color: Colors.redAccent.withAlpha(90))),
              child: const Icon(Icons.restart_alt_rounded,
                  color: Colors.redAccent, size: 28)),
            const SizedBox(height: 14),
            Text(_l.restartTitle, style: const TextStyle(
                color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              _l.restartBody(placed, _moves),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withAlpha(140), fontSize: 13)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: _kBorder))),
                child: Text(_l.cancelBtn, style: const TextStyle(
                    color: Colors.white60, fontWeight: FontWeight.w700)))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
                child: Text(_l.restartBtn, style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)))),
            ]),
          ]))));
    if (ok == true && mounted) _resetBoard();
  }

  void _resetBoard() {
    setState(() {
      for (final p in _allPieces) {
        p.isPlaced = false; p.currentRow = -1; p.currentCol = -1;
      }
      _board  = List.filled(_rows * _cols, null);
      _queue  = List.generate(_allPieces.length, (i) => i)..shuffle();
      _moves  = 0;
      _activePieceIdx    = null;
      _activeIsFromBoard = false;
      _activeBoardOrigin = null;
      _magnifierUsed     = false;
    });
    _advanceQueue();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_l.levelRestarted),
      backgroundColor: _kBgCard,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2)));
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  /// Textos en el idioma elegido (build se suscribe con watch).
  AppLocalizations get _l => context.read<LanguageProvider>().loc;

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
    backgroundColor: _kBgDeep,
    appBar: AppBar(
      backgroundColor: _kBgCard,
      foregroundColor: Colors.white,
      elevation: 0,
      bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _kBorder)),
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_l.levelN(widget.level),
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16)),
        Text(
          '${_l.piecesInfo(_rows, _cols, _rows * _cols)}'
          ' · ${_l.difficultyName(widget.level)}',
          style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ]),
      actions: [
        if (_allPieces.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(child: GestureDetector(
              onTap: _confirmReset,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withAlpha(110))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.restart_alt_rounded,
                      color: Colors.redAccent, size: 18),
                  const SizedBox(width: 5),
                  Text(_l.restartBtn, style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13, fontWeight: FontWeight.bold)),
                ]))))),
      ],
    ),
    body: Column(children: [
      Expanded(child: _loading
          ? _buildLoading()
          : _uiImage == null
              ? _buildPrompt()
              : _buildGame()),
    ]),
  );
  }

  Widget _buildLoading() => Center(child: Column(
    mainAxisSize: MainAxisSize.min, children: [
      const CircularProgressIndicator(color: _kAccent),
      const SizedBox(height: 14),
      Text(_l.loadingImage, style: const TextStyle(color: Colors.white60)),
      const SizedBox(height: 6),
      Text(_l.mayTakeSeconds,
          style: const TextStyle(color: Colors.white38, fontSize: 12)),
    ]));

  Widget _buildPrompt() {
    final (r, c) = PuzzleEngine.getDifficulty(widget.level);
    final hasError = _errorMsg != null;
    return Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: hasError
                ? [const Color(0xFF3a0a0a), const Color(0xFF5a1010)]
                : [_kBgCard, _kAccentD]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
                color: hasError
                    ? Colors.redAccent.withAlpha(80) : _kBorder)),
          child: Icon(
            hasError
                ? Icons.error_outline_rounded
                : widget.category == GameCategory.gallery
                    ? Icons.photo_library_rounded
                    : Icons.download_rounded,
            size: 48,
            color: hasError ? Colors.redAccent : _kAccent)),
        const SizedBox(height: 20),
        Text(_l.levelN(widget.level),
            style: const TextStyle(color: Colors.white,
                fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          '${_l.difficultyName(widget.level)}'
          ' · ${_l.piecesInfo(r, c, r * c)}',
          style: const TextStyle(color: Colors.white54, fontSize: 13)),

        if (hasError) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.redAccent.withAlpha(80))),
            child: Row(children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Colors.redAccent, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(
                _errorMsg!.replaceAll('Exception: ', ''),
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                maxLines: 3, overflow: TextOverflow.ellipsis)),
            ])),
        ],

        const SizedBox(height: 20),

        SizedBox(width: double.infinity, child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(colors: widget.category.gradient),
            boxShadow: [BoxShadow(
                color: widget.category.accentColor.withAlpha(100),
                blurRadius: 14, offset: const Offset(0, 4))]),
          child: ElevatedButton.icon(
            onPressed: widget.category == GameCategory.gallery
                ? _pickImage
                : _loadLevelImage,
            icon: Icon(
              hasError
                  ? Icons.refresh_rounded
                  : widget.category == GameCategory.gallery
                      ? Icons.add_photo_alternate
                      : Icons.download_rounded,
              color: Colors.white),
            label: Text(
              hasError
                  ? _l.retryBtn
                  : widget.category == GameCategory.gallery
                      ? _l.pickFromGallery
                      : _l.loadImageBtn,
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold, fontSize: 15)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)))))),
      ])));
  }

  Widget _buildGame() {
    final img = _uiImage!;
    return LayoutBuilder(builder: (ctx, constraints) {
      const panelH = 130.0; const infoH = 34.0;
      final availH    = constraints.maxHeight;
      final boardMax  = availH - panelH - infoH - 8;
      final boardSide = boardMax < constraints.maxWidth
          ? boardMax : constraints.maxWidth - 8;
      final cellSize  = boardSide / math.max(_rows, _cols);
      final pad       = cellSize * 0.28;

      return Column(children: [
        SizedBox(
          height: infoH,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              GestureDetector(
                onTap: _showFullImage,
                child: Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: widget.category.accentColor.withAlpha(180),
                        width: 1.5),
                    boxShadow: [BoxShadow(
                        color: widget.category.accentColor.withAlpha(60),
                        blurRadius: 6)]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.memory(_squareJpeg!, fit: BoxFit.cover)),
                )),
              const SizedBox(width: 8),
              Text(_l.movesN(_moves),
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
              const Spacer(),

              if (_uiImage != null)
                GestureDetector(
                  onTap: _magnifiers > 0 ? _useMagnifier : null,
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: _magnifiers > 0
                          ? const LinearGradient(colors: [_kYellow, _kYellowD])
                          : null,
                      color: _magnifiers > 0
                          ? null : Colors.white.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _magnifiers > 0
                            ? _kYellow.withAlpha(150)
                            : Colors.white.withAlpha(20))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('🔍', style: TextStyle(
                          fontSize: 14,
                          color: _magnifiers > 0
                              ? null : Colors.white38.withAlpha(100))),
                      const SizedBox(width: 3),
                      Text('$_magnifiers', style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _magnifiers > 0
                              ? Colors.black87 : Colors.white38)),
                    ]))),

              _buildProgressText(),
            ]))),

        Center(child: SizedBox(
          width: cellSize * _cols, height: cellSize * _rows,
          child: Stack(clipBehavior: Clip.none, children: [
            ...List.generate(_rows * _cols, (i) {
              final r = i ~/ _cols; final c = i % _cols;
              final isOrigin = _activeIsFromBoard && _activeBoardOrigin == i;
              final canPlace = _activePieceIdx != null;
              return Positioned(
                left: c * cellSize, top: r * cellSize,
                width: cellSize, height: cellSize,
                child: IgnorePointer(child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: isOrigin
                        ? _kYellow.withAlpha(30)
                        : (_board[i] == null && canPlace)
                            ? _kAccent.withAlpha(25)
                            : _kBgCard,
                    border: Border.all(
                      color: isOrigin
                          ? _kYellow.withAlpha(120)
                          : (_board[i] == null && canPlace)
                              ? _kAccent.withAlpha(80)
                              : _kBorder,
                      width: 1)),
                  child: _board[i] == null && canPlace && !isOrigin
                      ? Center(child: Icon(Icons.add_rounded,
                          color: _kAccent.withAlpha(160), size: 16))
                      : null)));
            }),

            ...List.generate(_rows * _cols, (i) {
              if (_board[i] == null) return const SizedBox.shrink();
              final piece  = _allPieces[_board[i]!];
              final conn   = _connectors.connFor(
                  piece.correctRow, piece.correctCol);
              final r = i ~/ _cols; final c = i % _cols;
              final isCorrect =
                  piece.correctRow == r && piece.correctCol == c;
              final isOrigin =
                  _activeIsFromBoard && _activeBoardOrigin == i;
              return Positioned(
                left: c * cellSize - pad, top: r * cellSize - pad,
                width: cellSize + pad * 2, height: cellSize + pad * 2,
                child: IgnorePointer(child: Opacity(
                  opacity: isOrigin ? 0.3 : 1.0,
                  child: _PieceWidget(
                    key: ValueKey('board_${_board[i]}'),
                    fullImage: img, conn: conn,
                    srcX: piece.srcX, srcY: piece.srcY,
                    srcW: piece.srcW, srcH: piece.srcH, pad: pad,
                    borderColor: isOrigin
                        ? _kYellow.withAlpha(160)
                        : isCorrect
                            ? Colors.greenAccent.withAlpha(230)
                            : Colors.white.withAlpha(70),
                    strokeW: isCorrect || isOrigin ? 2.5 : 1.2))));
            }),

            ...List.generate(_rows * _cols, (i) {
              final r = i ~/ _cols; final c = i % _cols;
              return Positioned(
                left: c * cellSize, top: r * cellSize,
                width: cellSize, height: cellSize,
                child: DragTarget<_DragData>(
                  onWillAcceptWithDetails: (d) => d.data.fromQueue,
                  onAcceptWithDetails: (details) {
                    if (details.data.fromQueue) _placeActiveOnCell(i);
                  },
                  builder: (ctx, candidates, _) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onCellTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      decoration: candidates.isNotEmpty
                          ? BoxDecoration(
                              color: _kAccent.withAlpha(50),
                              border: Border.all(
                                  color: _kAccent, width: 2.5),
                              borderRadius: BorderRadius.circular(4))
                          : null))));
            }),
          ]))),

        const SizedBox(height: 6),

        GestureDetector(
          onTap: () {
            if (_activePieceIdx == null &&
                _queue.isNotEmpty && !_activeIsFromBoard) {
              _advanceQueue();
            }
          },
          child: _buildActivePanel(img, cellSize, pad)),
      ]);
    });
  }

  Widget _buildProgressText() {
    final placed = _board.where((b) => b != null).length;
    final total  = _rows * _cols;
    if (placed == total) {
      return Text(_l.completeBang,
          style: const TextStyle(color: Colors.greenAccent,
              fontSize: 12, fontWeight: FontWeight.bold));
    }
    final pending = _queue.length +
        (_activePieceIdx != null && !_activeIsFromBoard ? 1 : 0);
    return Text(_l.placedLeft(placed, total, pending),
        style: const TextStyle(color: Colors.white54, fontSize: 12));
  }

  Widget _buildActivePanel(ui.Image img, double cellSize, double pad) {
    const panelH  = 130.0;
    const pieceH  = 90.0;
    final piecePad = pieceH * 0.28;

    Widget piece(int idx, Color border) => _PieceWidget(
      key: ValueKey('panel_$idx'),
      fullImage: img,
      conn: _connectors.connFor(
          _allPieces[idx].correctRow, _allPieces[idx].correctCol),
      srcX: _allPieces[idx].srcX, srcY: _allPieces[idx].srcY,
      srcW: _allPieces[idx].srcW, srcH: _allPieces[idx].srcH,
      pad: piecePad, borderColor: border, strokeW: 2.5,
    );

    return Container(
      height: panelH,
      decoration: BoxDecoration(
        color: _kBgPanel,
        border: Border(top: BorderSide(color: _kBorder, width: 1.5))),
      child: Row(children: [
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _activePieceIdx != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(
                    _activeIsFromBoard
                        ? Icons.swap_horiz_rounded
                        : Icons.touch_app_rounded,
                    size: 14,
                    color: _activeIsFromBoard ? _kYellow : _kAccent),
                  const SizedBox(width: 5),
                  Text(
                    _activeIsFromBoard ? _l.repositioning : _l.currentPiece,
                    style: TextStyle(
                        color: _activeIsFromBoard ? _kYellow : Colors.white70,
                        fontSize: 12, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 4),
                Text(
                  _activeIsFromBoard
                      ? _l.tapBoardCell
                      : _l.inQueue(_queue.length),
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
                if (_activeIsFromBoard) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _cancelPickFromBoard,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _kBorder)),
                      child: Text(_l.cancelBtn,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11)))),
                ],
              ])
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (_queue.isNotEmpty) ...[
                  Text(_l.tapToTake,
                      style: const TextStyle(color: _kAccent,
                          fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(_l.nextPieceLeft(_queue.length),
                      style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ] else ...[
                  Text(_l.noPiecesQueue,
                      style: const TextStyle(
                          color: Colors.white24, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(_l.tapPieceToMove,
                      style: const TextStyle(
                          color: Colors.white24, fontSize: 10)),
                ],
              ]),
        )),

        if (_activePieceIdx != null)
          ScaleTransition(
            scale: _pieceScale,
            child: Draggable<_DragData>(
              data: const _DragData(fromQueue: true, index: -1),
              feedback: Material(
                color: Colors.transparent,
                child: Opacity(opacity: 0.9, child: SizedBox(
                  width: pieceH + piecePad * 2,
                  height: pieceH + piecePad * 2,
                  child: piece(_activePieceIdx!, _kYellow)))),
              child: Container(
                width: pieceH + piecePad * 2 + 16,
                height: pieceH + piecePad * 2 + 16,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: _activeIsFromBoard
                      ? _kYellow.withAlpha(18)
                      : _kAccent.withAlpha(18),
                  border: Border.all(
                    color: _activeIsFromBoard
                        ? _kYellow.withAlpha(100)
                        : _kAccent.withAlpha(100),
                    width: 1.5)),
                child: Center(child: SizedBox(
                  width: pieceH + piecePad * 2,
                  height: pieceH + piecePad * 2,
                  child: piece(_activePieceIdx!,
                      _activeIsFromBoard ? _kYellow : _kAccent)))),
            ))

        else if (_queue.isNotEmpty)
          GestureDetector(
            onTap: _advanceQueue,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: pieceH + piecePad * 2 + 16,
              height: pieceH + piecePad * 2 + 16,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: _kAccent.withAlpha(20),
                border: Border.all(color: _kAccent.withAlpha(120), width: 2)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.add_rounded, color: _kAccent, size: 30),
                const SizedBox(height: 2),
                Text(_l.nextWord, style: const TextStyle(
                    color: _kAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ]))),

        Expanded(child: _queue.isNotEmpty && !_activeIsFromBoard
          ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(_l.nextWord,
                  style: const TextStyle(color: Colors.white24, fontSize: 10)),
              const SizedBox(height: 4),
              Opacity(opacity: 0.45, child: SizedBox(
                width: 46, height: 46,
                child: _PieceWidget(
                  key: ValueKey('next_${_queue[0]}'),
                  fullImage: img,
                  conn: _connectors.connFor(
                      _allPieces[_queue[0]].correctRow,
                      _allPieces[_queue[0]].correctCol),
                  srcX: _allPieces[_queue[0]].srcX,
                  srcY: _allPieces[_queue[0]].srcY,
                  srcW: _allPieces[_queue[0]].srcW,
                  srcH: _allPieces[_queue[0]].srcH,
                  pad: 46 * 0.28,
                  borderColor: Colors.white30, strokeW: 1.0))),
            ])
          : const SizedBox.shrink()),
      ]),
    );
  }

  void _showFullImage() {
    if (_squareJpeg == null) return;
    final rawName =
        CategoryPhotos.getLevelName(widget.category, widget.level);
    final levelName = rawName == null ? null : _l.animalName(rawName);
    showDialog(
      context: context, barrierColor: Colors.black87,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(_squareJpeg!,
                fit: BoxFit.contain, width: double.infinity)),
          if (levelName != null)
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20)),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withAlpha(200), Colors.transparent])),
                child: Row(children: [
                  Text(widget.category.emoji,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(levelName, style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold,
                      fontSize: 18,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
                ]))),
          Positioned(
            top: 8, right: 8,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withAlpha(150)),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 18)))),
        ])));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Diálogo de victoria
// ─────────────────────────────────────────────────────────────────────────────
class _SolvedDialog extends StatefulWidget {
  final int level, moves, rows, cols, starsEarned;
  final VoidCallback onMap, onReplay;
  final VoidCallback? onNext;
  final GameCategory category;
  final Uint8List? imageBytes;
  final RewardResult reward;
  const _SolvedDialog({
    required this.level, required this.moves,
    required this.rows, required this.cols,
    required this.starsEarned, required this.onMap, required this.onReplay,
    this.onNext,
    required this.category, required this.imageBytes, required this.reward,
  });
  @override State<_SolvedDialog> createState() => _SolvedDialogState();
}

class _SolvedDialogState extends State<_SolvedDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final loc           = context.watch<LanguageProvider>().loc;
    final rawName       =
        CategoryPhotos.getLevelName(widget.category, widget.level);
    final levelName     = rawName == null ? null : loc.animalName(rawName);
    final hasNamedPhoto = levelName != null && widget.imageBytes != null;
    final m             = widget.rows * widget.cols;

    return ScaleTransition(scale: _scale, child: Dialog(
      backgroundColor: _kBgCard,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _kBorder)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, __) => Transform.scale(
                scale: v.clamp(0.0, 1.5),
                child: Text(
                  widget.starsEarned == 5 ? '🏆'
                      : widget.starsEarned >= 3 ? '🎉' : '✅',
                  style: const TextStyle(fontSize: 36)))),
            const SizedBox(width: 10),
            Flexible(child: Text(loc.levelCompletedTitle,
                style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15, letterSpacing: 0.8))),
          ]),
          const SizedBox(height: 10),

          Row(mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final earned = i < widget.starsEarned;
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: earned ? 1.0 : 0.0),
                  duration: Duration(milliseconds: 300 + i * 100),
                  curve: Curves.elasticOut,
                  builder: (_, v, __) => Transform.scale(
                    scale: v.clamp(0.0, 1.5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(Icons.star_rounded,
                          color: earned ? _kYellow : Colors.white12,
                          size: 34))));
              })),
          const SizedBox(height: 4),
          Text(loc.starsLabel(widget.starsEarned),
              style: TextStyle(
                  color: widget.starsEarned == 5 ? _kYellow
                      : widget.starsEarned >= 3 ? Colors.greenAccent
                      : Colors.white60,
                  fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 10),

          if (hasNamedPhoto)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: Image.memory(widget.imageBytes!,
                        fit: BoxFit.contain, width: double.infinity)),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: const BoxDecoration(color: _kBgName),
                    child: Row(children: [
                      Text(widget.category.emoji,
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(levelName,
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold, fontSize: 16))),
                    ])),
                ])))
          else
            const SizedBox(height: 4),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _kBgPanel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kBorder)),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
              _stat(loc.boardWord, '${widget.rows}×${widget.cols}', _kAccent),
              _divider(),
              _stat(loc.movesShort, '${widget.moves}',
                  widget.starsEarned >= 4 ? _kYellow : Colors.white70),
              _divider(),
              _stat(loc.difficultyWord,
                  loc.difficultyName(widget.level),
                  Colors.purpleAccent),
            ])),
          const SizedBox(height: 6),
          Text(
            '≤$m=⭐×5  ≤${(m * 1.3).toInt()}=⭐×4'
            '  ≤${(m * 1.7).toInt()}=⭐×3',
            style: const TextStyle(color: Colors.white24, fontSize: 10),
            textAlign: TextAlign.center),

          if (widget.reward.coins > 0 || widget.reward.levelUps > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  _kYellow.withAlpha(25), _kYellowD.withAlpha(15)]),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kYellow.withAlpha(60))),
              child: Column(children: [
                Text(loc.rewardsTitle, style: const TextStyle(
                    color: _kYellow, fontSize: 10,
                    fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                  if (widget.reward.coins > 0)
                    _rewardChip('🪙', '+${widget.reward.coins}', _kYellow),
                  if (widget.reward.levelUps > 0)
                    _rewardChip('🔍', loc.magnifiersWon(widget.reward.levelUps), _kChatBlue),
                ]),
              ])),
          ],

          const SizedBox(height: 12),

          if (widget.onNext != null) ...[
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(colors: widget.category.gradient),
                  boxShadow: [BoxShadow(
                      color: widget.category.accentColor.withAlpha(90),
                      blurRadius: 12, offset: const Offset(0, 4))]),
                child: ElevatedButton.icon(
                  onPressed: widget.onNext,
                  icon: const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 20),
                  label: Text(loc.nextLevelN(widget.level + 1),
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w900, fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 13))))),
            const SizedBox(height: 8),
          ],

          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: widget.onMap,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white54,
                side: BorderSide(color: _kBorder),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 11)),
              child: Text(loc.mapBtn,
                  style: const TextStyle(fontSize: 13)))),
            const SizedBox(width: 8),
            Expanded(child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(colors: [_kAccent, _kAccentD])),
              child: ElevatedButton(
                onPressed: widget.onReplay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 11)),
                child: Text(loc.improveBtn,
                    style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 13))))),
          ]),
        ]),
      ),
    ));
  }

  Widget _stat(String label, String value, Color color) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ]);

  Widget _divider() => Container(height: 28, width: 1, color: _kBorder);

  Widget _rewardChip(String emoji, String label, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(80))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        ]));
}