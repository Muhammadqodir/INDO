import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// A file chosen by the user, ready to upload.
class Picked {
  const Picked(this.bytes, this.name);
  final Uint8List bytes;
  final String name;

  bool get isImage => RegExp(r'\.(jpe?g|png|webp|heic|gif)$', caseSensitive: false).hasMatch(name);

  MultipartFile get multipart => MultipartFile.fromBytes(bytes, filename: name);
}

final _images = ImagePicker();

Future<Picked?> pickPhoto({bool camera = false}) async {
  final x = await _images.pickImage(source: camera ? ImageSource.camera : ImageSource.gallery, maxWidth: 2560, imageQuality: 85);
  if (x == null) return null;
  return Picked(await x.readAsBytes(), x.name);
}

Future<List<Picked>> pickPhotos({int limit = 10}) async {
  final list = await _images.pickMultiImage(maxWidth: 2560, imageQuality: 85, limit: limit);
  return [for (final x in list.take(limit)) Picked(await x.readAsBytes(), x.name)];
}

Future<Picked?> pickAnyFile() async {
  final f = await FilePicker.pickFile();
  if (f == null) return null;
  return Picked(await f.readAsBytes(), f.name);
}

/// Laravel's `boolean` rule wants 1/0 in multipart forms.
int flag(bool v) => v ? 1 : 0;
