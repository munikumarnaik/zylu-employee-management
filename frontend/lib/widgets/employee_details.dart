import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/employee.dart';
import '../theme/app_theme.dart';
import 'employee_bits.dart';

enum DetailsAction { edit, delete }

/// Pops with a [DetailsAction]; the screen that opened it carries it out.
class EmployeeDetails extends StatelessWidget {
  const EmployeeDetails({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final e = employee;
    final c = context.colors;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: e.isHighlighted ? c.greenSurface : c.subtle,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 12, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EmployeeAvatar(e, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.name, style: context.text.titleLarge),
                      const SizedBox(height: 2),
                      Text(e.jobTitle, style: context.text.bodySmall),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (e.isHighlighted) const TenureBadge(),
                          StatusLabel(isActive: e.isActive),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _Detail('Employee code', e.code),
                _Detail('Department', e.department),
                _Detail('Joined', DateFormat('d MMMM y').format(e.joinedOn)),
                _Detail('Time with company', e.tenureLabel),
                _Detail('Email', e.email),
                _Detail('Phone', e.phone ?? 'Not provided'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () =>
                            Navigator.pop(context, DetailsAction.delete),
                        child: const Text('Delete'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.pop(context, DetailsAction.edit),
                        child: const Text('Edit'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: context.text.bodySmall)),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: SelectableText(value, style: context.text.bodyMedium),
          ),
        ],
      ),
    );
  }
}
