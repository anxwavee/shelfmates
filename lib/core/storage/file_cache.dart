import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class FileCache {
  Future<String?> read(String name);
  Future<void> write(String name, String contents);
}

class DiskFileCache implements FileCache {
  Future<File> _file(String name) async {
    final dir = await getApplicationCacheDirectory();
    return File('${dir.path}/$name');
  }

  @override
  Future<String?> read(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      return await file.readAsString();
    } on FileSystemException catch (e) {
      log('Cache read failed', name: 'FileCache', error: e);
      return null;
    }
  }

  @override
  Future<void> write(String name, String contents) async {
    try {
      final file = await _file(name);
      await file.writeAsString(contents);
    } on FileSystemException catch (e) {
      log('Cache write failed', name: 'FileCache', error: e);
    }
  }
}

class MemoryFileCache implements FileCache {
  final Map<String, String> files = {};

  @override
  Future<String?> read(String name) async => files[name];

  @override
  Future<void> write(String name, String contents) async {
    files[name] = contents;
  }
}
