import 'package:material_ui/material_ui.dart';

import '../models/employee.dart';
import '../theme/app_theme.dart';

class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar(this.employee, {super.key, this.size = 48});

  final Employee employee;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: employee.isHighlighted ? c.green : c.subtle,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Text(
          employee.initials,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * 0.34,
            fontWeight: FontWeight.w700,
            color: employee.isHighlighted ? c.onGreen : c.ink,
          ),
        ),
      ),
    );
  }
}

/// Says in words what the green surface means, so colour is not the only cue.
class TenureBadge extends StatelessWidget {
  const TenureBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: c.green,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Over 5 years',
        style: context.text.labelMedium!.copyWith(color: c.onGreen),
      ),
    );
  }
}

class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Filled when active, hollow when not. Green stays reserved for tenure.
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? c.ink : null,
            border: Border.all(color: isActive ? c.ink : c.muted, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          isActive ? 'Active' : 'Inactive',
          style: context.text.labelMedium!.copyWith(
            color: isActive ? c.ink : c.muted,
          ),
        ),
      ],
    );
  }
}
