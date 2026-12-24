import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/employee_api.dart';
import '../models/employee.dart';
import '../state/employee_controller.dart';
import '../theme/app_theme.dart';

/// Adds an employee, or edits [employee] when given. Pops with the saved one.
class EmployeeForm extends StatefulWidget {
  const EmployeeForm({super.key, required this.controller, this.employee});

  final EmployeeController controller;
  final Employee? employee;

  @override
  State<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<EmployeeForm> {
  final _formKey = GlobalKey<FormState>();

  late final _name = TextEditingController(text: widget.employee?.name);
  late final _email = TextEditingController(text: widget.employee?.email);
  late final _phone = TextEditingController(text: widget.employee?.phone);
  late final _jobTitle = TextEditingController(text: widget.employee?.jobTitle);
  late final _joinedText = TextEditingController(text: _format(_joinedOn));

  late String? _department = widget.employee?.department;
  late DateTime? _joinedOn = widget.employee?.joinedOn;
  late bool _isActive = widget.employee?.isActive ?? true;

  Map<String, String> _serverErrors = {};
  String? _formError;
  bool _isSaving = false;

  bool get _isEditing => widget.employee != null;

  static String _format(DateTime? date) =>
      date == null ? '' : DateFormat('d MMM y').format(date);

  @override
  void dispose() {
    for (final field in [_name, _email, _phone, _jobTitle, _joinedText]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joinedOn ?? now,
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Joining date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _joinedOn = picked;
      _joinedText.text = _format(picked);
      _serverErrors.remove('joined_on');
    });
  }

  Future<void> _submit() async {
    setState(() {
      _serverErrors = {};
      _formError = null;
    });
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final saved = await widget.controller.save(
        EmployeeDraft(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          jobTitle: _jobTitle.text.trim(),
          department: _department!,
          joinedOn: _joinedOn!,
          isActive: _isActive,
        ),
        id: widget.employee?.id,
      );
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _serverErrors = {...e.fieldErrors};
        _formError = e.message;
      });
      _formKey.currentState!.validate();
    }
  }

  /// Server message first, then "required", then any [extra] local rule.
  FormFieldValidator<String> _rule(
    String field,
    String requiredMessage, [
    String? Function(String value)? extra,
  ]) {
    return (value) {
      final text = (value ?? '').trim();
      if (_serverErrors[field] case final message?) return message;
      if (text.isEmpty) return requiredMessage;
      return extra?.call(text);
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final errorColor = Theme.of(context).colorScheme.error;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit employee' : 'Add employee',
                    style: context.text.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _textField(
              field: 'name',
              label: 'Full name',
              controller: _name,
              maxLength: 100,
              capitalization: TextCapitalization.words,
              validator: _rule('name', 'Enter a name.'),
            ),
            _textField(
              field: 'email',
              label: 'Work email',
              controller: _email,
              maxLength: 255,
              keyboardType: TextInputType.emailAddress,
              validator: _rule(
                'email',
                'Enter an email address.',
                (value) => RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(value)
                    ? null
                    : 'Enter a valid email address.',
              ),
            ),
            _textField(
              field: 'phone',
              label: 'Phone (optional)',
              controller: _phone,
              maxLength: 20,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (_serverErrors['phone'] case final message?) return message;
                return RegExp(r'^[0-9+() -]*$').hasMatch((value ?? '').trim())
                    ? null
                    : 'Use only digits, spaces and + - ( ).';
              },
            ),
            _textField(
              field: 'job_title',
              label: 'Job title',
              controller: _jobTitle,
              maxLength: 100,
              capitalization: TextCapitalization.words,
              validator: _rule('job_title', 'Enter a job title.'),
            ),
            DropdownButtonFormField<String>(
              initialValue: _department,
              isExpanded: true,
              borderRadius: BorderRadius.circular(14),
              dropdownColor: c.surface,
              style: context.text.bodyLarge,
              decoration: const InputDecoration(labelText: 'Department'),
              items: [
                for (final name in widget.controller.departments)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              validator: _rule('department', 'Choose a department.'),
              onChanged: (value) {
                _department = value;
                _serverErrors.remove('department');
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _joinedText,
              readOnly: true,
              onTap: _pickDate,
              style: context.text.bodyLarge,
              decoration: const InputDecoration(
                labelText: 'Joining date',
                suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
              ),
              validator: _rule('joined_on', 'Choose a joining date.'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Active employee', style: context.text.bodyLarge),
              subtitle: Text(
                'Turn off when someone has left.',
                style: context.text.bodySmall,
              ),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            if (_formError case final message?) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: context.text.bodyMedium!.copyWith(color: errorColor),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _submit,
              child: _isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Save changes' : 'Add employee'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required String field,
    required String label,
    required TextEditingController controller,
    required int maxLength,
    required FormFieldValidator<String> validator,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLength: maxLength,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        textInputAction: TextInputAction.next,
        style: context.text.bodyLarge,
        decoration: InputDecoration(labelText: label, counterText: ''),
        onChanged: (_) => _serverErrors.remove(field),
        validator: validator,
      ),
    );
  }
}
