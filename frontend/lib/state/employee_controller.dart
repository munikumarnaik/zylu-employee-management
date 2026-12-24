import 'package:flutter/foundation.dart';

import '../data/employee_api.dart';
import '../models/employee.dart';

enum StatusFilter { all, highlighted, active, inactive }

enum SortOption {
  name('Name'),
  longestServing('Longest serving'),
  newest('Newest');

  const SortOption(this.label);
  final String label;
}

/// Holds the directory and the current search, filter and sort choices.
class EmployeeController extends ChangeNotifier {
  EmployeeController(this._api);

  final EmployeeApi _api;

  Directory? _directory;
  String? error;
  bool isLoading = false;
  int _latestLoad = 0;

  String _query = '';
  StatusFilter _status = StatusFilter.all;
  String? _department;
  SortOption _sort = SortOption.name;

  bool get hasData => _directory != null;
  DirectorySummary get summary =>
      _directory?.summary ?? const DirectorySummary();
  List<String> get departments => _directory?.departments ?? const [];

  String get query => _query;
  StatusFilter get status => _status;
  String? get department => _department;
  SortOption get sort => _sort;
  bool get isFiltered =>
      _query.trim().isNotEmpty ||
      _status != StatusFilter.all ||
      _department != null;

  set query(String value) => _change(() => _query = value);
  set status(StatusFilter value) => _change(() => _status = value);
  set department(String? value) => _change(() => _department = value);
  set sort(SortOption value) => _change(() => _sort = value);

  void clearFilters() => _change(() {
    _query = '';
    _status = StatusFilter.all;
    _department = null;
  });

  List<Employee> get visibleEmployees {
    final needle = _query.trim().toLowerCase();
    final result = [
      for (final employee in _directory?.employees ?? const <Employee>[])
        if (_matches(employee, needle)) employee,
    ];
    return result..sort(_compare);
  }

  bool _matches(Employee e, String needle) {
    final statusMatches = switch (_status) {
      StatusFilter.all => true,
      StatusFilter.highlighted => e.isHighlighted,
      StatusFilter.active => e.isActive,
      StatusFilter.inactive => !e.isActive,
    };
    return statusMatches &&
        (_department == null || e.department == _department) &&
        [
          e.name,
          e.email,
          e.code,
          e.jobTitle,
        ].any((text) => text.toLowerCase().contains(needle));
  }

  int _compare(Employee a, Employee b) {
    final primary = switch (_sort) {
      SortOption.name => 0,
      SortOption.longestServing => a.joinedOn.compareTo(b.joinedOn),
      SortOption.newest => b.joinedOn.compareTo(a.joinedOn),
    };
    return primary != 0
        ? primary
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  /// Loads or refreshes. If a refresh fails, the last good data stays visible.
  Future<void> load() async {
    final thisLoad = ++_latestLoad;
    _change(() {
      isLoading = true;
      error = null;
    });

    Directory? loaded;
    String? failure;
    try {
      loaded = await _api.fetchDirectory();
    } on ApiException catch (e) {
      failure = e.message;
    }

    // A newer load has started; its result wins.
    if (thisLoad != _latestLoad) return;
    _change(() {
      _directory = loaded ?? _directory;
      error = failure;
      isLoading = false;
    });
  }

  /// Creates when [id] is null, otherwise updates. Throws [ApiException].
  Future<Employee> save(EmployeeDraft draft, {int? id}) async {
    final saved = id == null
        ? await _api.create(draft)
        : await _api.update(id, draft);
    await load();
    return saved;
  }

  Future<void> delete(int id) async {
    await _api.delete(id);
    await load();
  }

  void _change(VoidCallback update) {
    update();
    notifyListeners();
  }
}
