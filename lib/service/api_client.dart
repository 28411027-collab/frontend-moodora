import '../config/api_config.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

typedef RowData = Map<String, dynamic>;

class ApiError implements Exception {
  final int status;
  final String message;
  ApiError(this.status, this.message);
  @override
  String toString() => message;
}

class Api {
  static const base = ApiConfig.baseUrl;
  final String url;
  final http.Client client;
  String? token;
  Api({this.url = base, http.Client? transport})
    : client = transport ?? http.Client();

  Future<RowData> request(String method, String path, [RowData? body]) async {
    final public = path.startsWith('/auth/');
    final session = token;
    if (!public && session == null)
      throw ApiError(401, 'Please sign in again.');
    final req = http.Request(method, Uri.parse('$url$path'));
    req.headers['Accept'] = 'application/json';
    if (!public) req.headers['Authorization'] = 'Bearer $session';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json; charset=utf-8';
      req.body = jsonEncode(body);
    }
    final res = await client
        .send(req)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 20));
    if (!public && session != token) throw ApiError(0, 'Your session changed.');
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as RowData;
    if (res.statusCode >= 300)
      throw ApiError(
        res.statusCode,
        json['error']?['message'] ?? 'Request failed (${res.statusCode})',
      );
    return json;
  }

  Future<RowData> one(
    String path, {
    String method = 'GET',
    RowData? body,
  }) async => (await request(method, path, body))['data'] as RowData;
  Future<List<RowData>> list(String path) async {
    final rows = <RowData>[];
    for (int page = 1; ; page++) {
      final result = await request(
        'GET',
        path == '/catatan-mood' ? '$path?page=$page&limit=100' : path,
      );
      final batch = (result['data'] as List).cast<RowData>();
      rows.addAll(batch);
      if (batch.isEmpty || rows.length >= (result['meta']?['total'] ?? 0))
        break;
    }
    return rows;
  }

  Future<void> login(RowData credentials) async {
    final data = await one('/auth/login', method: 'POST', body: credentials);
    token = data['token'] as String;
  }

  Future<RowData> register(RowData data) =>
      one('/auth/register', method: 'POST', body: data);
  Future<RowData> save(String path, RowData data, [int? id]) => one(
    id == null ? path : '$path/$id',
    method: id == null ? 'POST' : 'PUT',
    body: data,
  );
  Future<void> remove(String path) async {
    await request('DELETE', path);
  }
}

String englishError(ApiError e) {
  if (e.status == 401)
    return 'Please check your sign-in details or sign in again.';
  if (e.status == 409) return 'This record already exists. Check your email.';
  if (e.status == 403) return 'You do not have permission to change this.';
  if (e.status == 404)
    return 'That record is no longer available. Refresh the page.';
  if (e.status == 429) return 'Too many attempts. Try again in a minute.';
  if (e.status >= 500)
    return 'Server error. Refresh and check whether the record is in use.';
  if (e.message.contains('password lama'))
    return 'Check your current password.';
  if (e.message.contains('wajib'))
    return 'Please complete the required fields.';
  return e.message;
}
