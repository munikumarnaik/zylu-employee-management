import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/employee.dart';

/// A failure with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.fieldErrors = const {}});

  final String message;

  /// Laravel validation errors, first message per field.
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

class EmployeeApi {
  EmployeeApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 15);

  Future<Directory> fetchDirectory() async =>
      Directory.fromJson((await _send('GET', '/employees'))!);

  Future<Employee> create(EmployeeDraft draft) async =>
      _employee(await _send('POST', '/employees', draft.toJson()));

  Future<Employee> update(int id, EmployeeDraft draft) async =>
      _employee(await _send('PUT', '/employees/$id', draft.toJson()));

  Future<void> delete(int id) => _send('DELETE', '/employees/$id');

  Employee _employee(Map<String, dynamic>? json) =>
      Employee.fromJson(json!['data'] as Map<String, dynamic>);

  Future<Map<String, dynamic>?> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } on Exception {
      throw const ApiException(
        'Could not reach the server. Check that the API is running, then try again.',
      );
    }

    if (response.statusCode == 204) return null;

    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('The server sent an unexpected response.');
    }
    if (json is! Map<String, dynamic>) {
      throw const ApiException('The server sent an unexpected response.');
    }
    if (response.statusCode < 300) return json;

    if (response.statusCode == 422) {
      final errors = json['errors'] as Map<String, dynamic>? ?? {};
      throw ApiException(
        'Please fix the highlighted fields.',
        fieldErrors: {
          for (final entry in errors.entries)
            entry.key: (entry.value as List).first as String,
        },
      );
    }
    if (response.statusCode == 404) {
      throw const ApiException('This employee no longer exists.');
    }
    throw const ApiException(
      'Something went wrong on the server. Please try again.',
    );
  }
}
