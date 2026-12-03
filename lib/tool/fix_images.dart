// ─────────────────────────────────────────────────────────────────────────────
//  Revisa y repara las fotos de assets/images/*.jpg
//
//  Uso (desde la carpeta raíz del proyecto, donde está pubspec.yaml):
//      dart run tool/fix_images.dart
//
//  - Detecta el formato REAL de cada archivo (WebP, PNG, AVIF, HTML…).
//  - Convierte a JPEG auténtico los que se puedan leer.
//  - Guarda una copia del original en images_backup/ (fuera de assets).
//  - Lista los que no se pueden convertir para que los cambies a mano.
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as image_lib;

String detectFormat(Uint8List b) {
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
    return 'ISO ($brand)';
  }
  if (at('version https://git-lfs'.codeUnits)) return 'puntero de Git LFS';
  if (at([0x3C])) return 'HTML/texto';
  return 'desconocido';
}

void main() {
  final dir = Directory('assets/images');
  if (!dir.existsSync()) {
    stderr.writeln('No encuentro assets/images. Ejecuta el script desde la '
        'raíz del proyecto (donde está pubspec.yaml).');
    exit(1);
  }

  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.jpg'))
      .toList()
    ..sort((a, b) {
      int n(File f) => int.tryParse(
              f.uri.pathSegments.last.split('.').first) ?? 1 << 30;
      return n(a).compareTo(n(b));
    });

  final backup = Directory('images_backup')..createSync(recursive: true);
  int ok = 0, fixed = 0;
  final broken = <String>[];

  for (final f in files) {
    final name  = f.uri.pathSegments.last;
    final bytes = f.readAsBytesSync();
    final fmt   = detectFormat(bytes);

    if (fmt == 'JPEG' && image_lib.decodeJpg(bytes) != null) {
      ok++;
      continue;
    }

    final decoded = image_lib.decodeImage(bytes);
    if (decoded == null) {
      broken.add('$name → $fmt (${bytes.length} bytes)');
      continue;
    }

    File('${backup.path}/$name').writeAsBytesSync(bytes);
    f.writeAsBytesSync(image_lib.encodeJpg(decoded, quality: 90));
    fixed++;
    stdout.writeln('✔ $name: era $fmt → convertido a JPEG');
  }

  stdout.writeln('');
  stdout.writeln('Revisados: ${files.length}  ·  Correctos: $ok  ·  '
      'Convertidos: $fixed  ·  Sin arreglar: ${broken.length}');
  if (broken.isNotEmpty) {
    stdout.writeln('');
    stdout.writeln('Estos archivos no se pueden leer; ábrelos y guárdalos '
        'como JPG, o vuelve a descargarlos:');
    for (final b in broken) {
      stdout.writeln('  ✘ $b');
    }
  }
  if (fixed > 0) {
    stdout.writeln('');
    stdout.writeln('Originales guardados en images_backup/. Para ver los '
        'cambios, para la app y vuelve a lanzarla (no basta con hot reload).');
  }
}