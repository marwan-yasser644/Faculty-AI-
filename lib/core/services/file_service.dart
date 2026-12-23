import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// A file chosen by the student.
class PickedFile {
  const PickedFile(this.name, this.size, this.read);

  final String name;
  final int size;
  final Future<Uint8List> Function() read;
}

class FileService {
  /// PDF and pictures only, because the server takes nothing else.
  Future<List<PickedFile>> pick() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
    );
    return [
      for (final file in files)
        PickedFile(file.name, await file.length() ?? 0, file.readAsBytes),
    ];
  }

  Future<Directory> _folder() async =>
      Directory('${(await getTemporaryDirectory()).path}/request_files');

  /// Shows a private file in the PDF or picture app of the phone. The copy
  /// stays in the private folder of this app and the next one replaces it.
  /// False when no app can open it.
  Future<bool> open(String name, Uint8List bytes) async {
    await clear();
    final folder = await (await _folder()).create(recursive: true);
    final safeName = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_');
    final file = await File('${folder.path}/$safeName').writeAsBytes(bytes, flush: true);
    return (await OpenFilex.open(file.path)).type == ResultType.done;
  }

  /// Called on logout, so the next student cannot find the file.
  Future<void> clear() async {
    try {
      final folder = await _folder();
      if (await folder.exists()) await folder.delete(recursive: true);
    } catch (_) {
      // The phone clears this folder by itself too.
    }
  }
}
