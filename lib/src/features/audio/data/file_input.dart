import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// Resultado de selección de archivo WAV
class PickedWav {
  final String? path; // Usar en desktop/mobile
  final Uint8List? bytes; // Usar en web
  final String name; // Nombre del archivo

  PickedWav({required this.path, required this.bytes, required this.name});
}

class FileInput {
  /// Permite seleccionar un archivo WAV desde el sistema.
  ///
  /// En mobile/desktop devuelve [path], en web devuelve [bytes].
  Future<PickedWav?> pickWav() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav'],
      withData: true, // en web esto es obligatorio
    );

    if (res == null || res.files.isEmpty) return null;

    final file = res.files.single;

    return PickedWav(
      path: file.path, // puede ser null en web
      bytes: file.bytes, // puede ser null en desktop
      name: file.name,
    );
  }
}
