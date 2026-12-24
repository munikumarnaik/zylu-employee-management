import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_employees/state/employee_controller.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;
  late EmployeeController controller;

  List<int> visibleIds() => [for (final e in controller.visibleEmployees) e.id];

  setUp(() async {
    server = FakeServer();
    controller = EmployeeController(server.api);
    await controller.load();
  });

  test('R1: shows everyone, sorted by name, by default', () {
    expect(visibleIds(), [1, 2, 3]);
  });

  test('R5: filters by status', () {
    controller.status = StatusFilter.highlighted;
    expect(visibleIds(), [1]);
    controller.status = StatusFilter.active;
    expect(visibleIds(), [1, 2]);
    controller.status = StatusFilter.inactive;
    expect(visibleIds(), [3]);
  });

  test('R5: combines search and department, and clears both', () {
    controller.query = '  CHITRA ';
    expect(visibleIds(), [3]);
    controller.department = 'Engineering';
    expect(visibleIds(), isEmpty);
    controller.clearFilters();
    expect(visibleIds(), [1, 2, 3]);
  });

  test('R5: searches by employee code', () {
    controller.query = 'zy-0002';
    expect(visibleIds(), [2]);
  });

  test('R5: sorts by joining date', () {
    controller.sort = SortOption.longestServing;
    expect(visibleIds(), [3, 1, 2]);
    controller.sort = SortOption.newest;
    expect(visibleIds(), [2, 1, 3]);
  });

  test('R6: summary ignores filters', () {
    controller.query = 'nobody';
    expect(controller.summary.total, 3);
    expect(controller.summary.highlighted, 1);
  });

  test('R8: a failed refresh keeps the last good data', () async {
    server.isDown = true;
    await controller.load();
    expect(controller.error, contains('Could not reach the server'));
    expect(visibleIds(), [1, 2, 3]);
  });
}
