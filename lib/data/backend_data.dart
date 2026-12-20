import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import 'session.dart';

/// Authenticated calls for user-owned data; the mobile app never opens a DB connection.
class BackendData {
  static Map<String, String> get headers => {
    'Content-Type': 'application/json; charset=utf-8',
    if (Session.accessToken != null) 'Authorization': 'Bearer ${Session.accessToken}',
  };

  static Uri uri(String path) => Uri.parse('$apiBaseUrl$path');

  static Future<http.Response> request(String method, String path, [Object? body]) async {
    final u = uri(path);
    final encoded = body == null ? null : jsonEncode(body);
    final response = switch (method) {
      'GET' => await http.get(u, headers: headers),
      'PUT' => await http.put(u, headers: headers, body: encoded),
      'POST' => await http.post(u, headers: headers, body: encoded),
      'DELETE' => await http.delete(u, headers: headers),
      _ => throw ArgumentError.value(method),
    };
    if (response.statusCode >= 300) {
      throw StateError('HTTP ${response.statusCode}: ${utf8.decode(response.bodyBytes)}');
    }
    return response;
  }

  static Future<List<dynamic>> list(String path) async =>
      jsonDecode(utf8.decode((await request('GET', path)).bodyBytes)) as List<dynamic>;

  static Future<Map<String, dynamic>> map(String path) async =>
      jsonDecode(utf8.decode((await request('GET', path)).bodyBytes)) as Map<String, dynamic>;

  static Future<void> put(String path, Object body) async { await request('PUT', path, body); }
  static Future<void> delete(String path) async { await request('DELETE', path); }

  static Future<Uint8List> download(String path) async =>
      (await request('GET', path)).bodyBytes;

  static Future<void> upload(String path, Uint8List bytes) async {
    final h = Map<String, String>.from(headers)..['Content-Type'] = 'image/jpeg';
    final r = await http.put(uri(path), headers: h, body: bytes);
    if (r.statusCode >= 300) throw StateError('HTTP ${r.statusCode}');
  }
}
