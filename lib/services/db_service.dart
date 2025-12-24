import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/contact.dart';
import 'auth_memory.dart';

class DBService {
  DBService._();
  static final DBService instance = DBService._();

  static const String _baseUrl = 'http://localhost:3001/api';
  final http.Client _client = http.Client();

  Future<void> init() async {
    // Optionally ping the health endpoint
    try {
      await _client
          .get(Uri.parse('http://localhost:3001/health'))
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // ignore; server might be offline during app start
    }
  }

  // ==================== USERS (Auth) ====================
  Future<int> insertUser(String name, String email, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/register');
    final resp = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (resp.statusCode == 201) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final id = data['id'] as int;
      AuthMemory.saveUser(id, email, password);
      return id;
    }
    if (resp.statusCode == 409) {
      final msg = _extractError(resp.body) ?? 'Cet email est déjà utilisé';
      throw Exception(msg);
    }
    final msg = _extractError(resp.body) ?? 'Erreur lors de l’inscription';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  Future<int?> getUser(String email, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/login');
    final resp = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final id = data['id'] as int;
      AuthMemory.saveUser(id, email, password);
      return id;
    }
    if (resp.statusCode == 401) return null;
    final msg = _extractError(resp.body) ?? 'Erreur de connexion';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  Future<bool> userExists(String email) async {
    // No direct endpoint; attempt login with impossible password to check existence is fragile.
    // Instead, rely on backend 409 during registration.
    return false;
  }

  // ==================== CONTACTS ====================
  Future<Contact> insertContact(Contact contact) async {
    if (AuthMemory.userId == null) {
      throw Exception('Vous devez être connecté pour ajouter un contact');
    }

    final uri = Uri.parse('$_baseUrl/contacts');
    final body = contact.toApiMap(AuthMemory.userId);

    final resp = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (resp.statusCode == 201) {
      return Contact.fromApi(jsonDecode(resp.body) as Map<String, dynamic>);
    }

    final msg = _extractError(resp.body) ?? 'Erreur lors de la création';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  Future<Contact> updateContact(Contact contact) async {
    final uri = Uri.parse('$_baseUrl/contacts/${contact.id}');
    final resp = await _client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(contact.toApiMap(AuthMemory.userId)),
    );
    if (resp.statusCode == 200) {
      return Contact.fromApi(jsonDecode(resp.body) as Map<String, dynamic>);
    }
    final msg = _extractError(resp.body) ?? 'Erreur lors de la mise à jour';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  Future<void> deleteContact(int id) async {
    final uri = Uri.parse('$_baseUrl/contacts/$id');
    final resp = await _client.delete(uri);
    if (resp.statusCode != 204) {
      final msg = _extractError(resp.body) ?? 'Erreur lors de la suppression';
      throw Exception('$msg (code ${resp.statusCode})');
    }
  }

  Future<List<Contact>> getContacts() async {
    if (AuthMemory.userId == null) return [];
    final uri = Uri.parse('$_baseUrl/contacts?userId=${AuthMemory.userId}');
    final resp = await _client.get(uri);
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as List<dynamic>;
      return data
          .map((e) => Contact.fromApi(e as Map<String, dynamic>))
          .toList();
    }
    final msg = _extractError(resp.body) ?? 'Erreur de récupération';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  // ==================== IMAGE UPLOAD ====================
  Future<String> uploadImage(Uint8List imageBytes, String fileName) async {
    final uri = Uri.parse('$_baseUrl/upload');
    final request = http.MultipartRequest('POST', uri);

    // Use fromBytes for web compatibility
    final file = http.MultipartFile.fromBytes(
      'image',
      imageBytes,
      filename: fileName,
    );
    request.files.add(file);

    final streamedResponse = await _client.send(request);
    final resp = await http.Response.fromStream(streamedResponse);

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final imageUrl = data['imageUrl'] as String;
      // Return full URL
      return 'http://localhost:3001$imageUrl';
    }
    final msg = _extractError(resp.body) ?? 'Erreur lors de l\'upload';
    throw Exception('$msg (code ${resp.statusCode})');
  }

  String? _extractError(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data['error'] is String)
        return data['error'] as String;
    } catch (_) {
      // ignore
    }
    return null;
  }
}
