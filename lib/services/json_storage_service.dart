import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class JsonStorageService {
  Future<File> _file(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  Future<List<dynamic>> readList(String fileName) async {
    final file = await _file(fileName);
    if (!await file.exists()) {
      return [];
    }

    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      return [];
    }

    final decoded = jsonDecode(content);
    return decoded is List ? decoded : [];
  }

  Future<Map<String, dynamic>> readMap(String fileName) async {
    final file = await _file(fileName);
    if (!await file.exists()) {
      return {};
    }

    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      return {};
    }

    final decoded = jsonDecode(content);
    return decoded is Map<String, dynamic> ? decoded : {};
  }

  Future<void> writeList(String fileName, List<dynamic> data) async {
    final file = await _file(fileName);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
  }

  Future<void> writeMap(String fileName, Map<String, dynamic> data) async {
    final file = await _file(fileName);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
  }
}
