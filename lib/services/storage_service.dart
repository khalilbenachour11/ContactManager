import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/contact.dart';


class StorageService {
  static const _fileName = 'contacts.json';

  // مسار الملف داخل Documents/AppData للتطبيق
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_fileName');
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString('[]'); // ملف JSON فارغ
    }
    return file;
  }

  // قراءة جميع الكونتاكت من JSON
  static Future<List<Contact>> readAll() async {
    try {
      final file = await _getFile();
      final raw = await file.readAsString();
      final data = jsonDecode(raw) as List;
      return data.map((e) => Contact.fromJson(e)).toList();
    } catch (_) {
      return <Contact>[];
    }
  }

  // كتابة القائمة كاملة في JSON
  static Future<void> writeAll(List<Contact> contacts) async {
    final file = await _getFile();
    final data = contacts.map((c) => c.toJson()).toList();
    await file.writeAsString(jsonEncode(data), flush: true);
  }
}
