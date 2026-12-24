import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zylu_employees/data/employee_api.dart';

Map<String, dynamic> employeeJson(
  int id,
  String name, {
  String department = 'Engineering',
  String jobTitle = 'Engineer',
  String joinedOn = '2024-01-01',
  bool isActive = true,
  bool isHighlighted = false,
  int years = 2,
}) => {
  'id': id,
  'employee_code': 'ZY-${'$id'.padLeft(4, '0')}',
  'name': name,
  'email': '${name.split(' ').first.toLowerCase()}@example.com',
  'phone': null,
  'job_title': jobTitle,
  'department': department,
  'joined_on': joinedOn,
  'is_active': isActive,
  'tenure': {'years': years, 'months': 0},
  'is_highlighted': isHighlighted,
};

final samplePeople = [
  employeeJson(
    1,
    'Ananya Rao',
    joinedOn: '2017-03-13',
    isHighlighted: true,
    years: 9,
  ),
  employeeJson(
    2,
    'Bharat Das',
    department: 'Sales',
    joinedOn: '2025-06-01',
    years: 1,
  ),
  // Long serving but inactive, so the server does not highlight them.
  employeeJson(
    3,
    'Chitra Sen',
    department: 'Sales',
    joinedOn: '2015-01-01',
    isActive: false,
    years: 11,
  ),
];

/// Stands in for the Laravel API at the HTTP level, so real parsing is tested.
class FakeServer {
  FakeServer([List<Map<String, dynamic>>? people])
    : people = [...people ?? samplePeople];

  List<Map<String, dynamic>> people;
  bool isDown = false;
  Map<String, List<String>>? validationErrors;
  Map<String, dynamic>? lastBody;

  late final api = EmployeeApi(
    baseUrl: 'http://test/api',
    client: MockClient(_handle),
  );

  Future<http.Response> _handle(http.Request request) async {
    if (isDown) throw http.ClientException('offline');
    if (request.body.isNotEmpty) {
      lastBody = jsonDecode(request.body) as Map<String, dynamic>;
    }

    switch (request.method) {
      case 'GET':
        final active = people.where((p) => p['is_active'] == true).length;
        return _json(200, {
          'data': people,
          'meta': {
            'summary': {
              'total': people.length,
              'active': active,
              'inactive': people.length - active,
              'highlighted': people
                  .where((p) => p['is_highlighted'] == true)
                  .length,
            },
            'departments': ['Engineering', 'Sales'],
          },
        });
      case 'DELETE':
        final id = int.parse(request.url.pathSegments.last);
        people = people.where((p) => p['id'] != id).toList();
        return http.Response('', 204);
      default:
        if (validationErrors case final errors?) {
          return _json(422, {'message': 'Invalid', 'errors': errors});
        }
        final isCreate = request.method == 'POST';
        final id = isCreate ? 99 : int.parse(request.url.pathSegments.last);
        final saved = {
          ...employeeJson(id, lastBody!['name'] as String),
          ...lastBody!,
        };
        people = [...people.where((p) => p['id'] != id), saved];
        return _json(isCreate ? 201 : 200, {'data': saved});
    }
  }

  http.Response _json(int status, Object body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );
}
