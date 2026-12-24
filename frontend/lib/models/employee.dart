class Employee {
  const Employee({
    required this.id,
    required this.code,
    required this.name,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.department,
    required this.joinedOn,
    required this.isActive,
    required this.tenureYears,
    required this.tenureMonths,
    required this.isHighlighted,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    final tenure = json['tenure'] as Map<String, dynamic>;
    return Employee(
      id: json['id'] as int,
      code: json['employee_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      jobTitle: json['job_title'] as String,
      department: json['department'] as String,
      joinedOn: DateTime.parse(json['joined_on'] as String),
      isActive: json['is_active'] as bool,
      tenureYears: tenure['years'] as int,
      tenureMonths: tenure['months'] as int,
      isHighlighted: json['is_highlighted'] as bool,
    );
  }

  final int id;
  final String code;
  final String name;
  final String email;
  final String? phone;
  final String jobTitle;
  final String department;
  final DateTime joinedOn;
  final bool isActive;
  final int tenureYears;
  final int tenureMonths;

  /// Decided by the server (spec R2); the app never recalculates it.
  final bool isHighlighted;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    final letters = parts.length == 1
        ? [parts.first]
        : [parts.first, parts.last];
    return letters
        .where((part) => part.isNotEmpty)
        .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
        .join();
  }

  String get tenureLabel {
    if (tenureYears == 0 && tenureMonths == 0) return 'Under a month';
    return [
      if (tenureYears > 0) '$tenureYears ${tenureYears == 1 ? 'yr' : 'yrs'}',
      if (tenureMonths > 0) '$tenureMonths ${tenureMonths == 1 ? 'mo' : 'mos'}',
    ].join(' ');
  }
}

/// The fields a person can edit; everything else is produced by the server.
class EmployeeDraft {
  const EmployeeDraft({
    required this.name,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.department,
    required this.joinedOn,
    required this.isActive,
  });

  final String name;
  final String email;
  final String phone;
  final String jobTitle;
  final String department;
  final DateTime joinedOn;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone.isEmpty ? null : phone,
    'job_title': jobTitle,
    'department': department,
    'joined_on': joinedOn.toIso8601String().substring(0, 10),
    'is_active': isActive,
  };
}

class DirectorySummary {
  const DirectorySummary({
    this.total = 0,
    this.active = 0,
    this.inactive = 0,
    this.highlighted = 0,
  });

  factory DirectorySummary.fromJson(Map<String, dynamic> json) =>
      DirectorySummary(
        total: json['total'] as int,
        active: json['active'] as int,
        inactive: json['inactive'] as int,
        highlighted: json['highlighted'] as int,
      );

  final int total;
  final int active;
  final int inactive;
  final int highlighted;
}

/// Everything `GET /employees` returns.
class Directory {
  const Directory({
    required this.employees,
    required this.summary,
    required this.departments,
  });

  factory Directory.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>;
    return Directory(
      employees: [
        for (final item in json['data'] as List)
          Employee.fromJson(item as Map<String, dynamic>),
      ],
      summary: DirectorySummary.fromJson(
        meta['summary'] as Map<String, dynamic>,
      ),
      departments: (meta['departments'] as List).cast<String>(),
    );
  }

  final List<Employee> employees;
  final DirectorySummary summary;
  final List<String> departments;
}
