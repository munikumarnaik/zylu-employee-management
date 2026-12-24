import 'package:material_ui/material_ui.dart';

import '../state/employee_controller.dart';
import '../theme/app_theme.dart';

/// Organisation-wide counts that double as the status filter.
class SummaryTiles extends StatelessWidget {
  const SummaryTiles({super.key, required this.controller});

  final EmployeeController controller;

  @override
  Widget build(BuildContext context) {
    final summary = controller.summary;
    final tiles = [
      _tile('All employees', summary.total, StatusFilter.all),
      _tile(
        'Active, over 5 years',
        summary.highlighted,
        StatusFilter.highlighted,
      ),
      _tile('Active', summary.active, StatusFilter.active),
      _tile('Inactive', summary.inactive, StatusFilter.inactive),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 720 ? 2 : 4;
        const gap = 12.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }

  Widget _tile(String label, int count, StatusFilter filter) => _SummaryTile(
    label: label,
    count: count,
    isGreen: filter == StatusFilter.highlighted,
    isSelected: controller.status == filter,
    onTap: () => controller.status = filter,
  );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.count,
    required this.isGreen,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isGreen;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = isGreen ? c.green : c.ink;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isGreen ? c.greenSurface : c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected ? accent : (isGreen ? c.greenLine : c.line),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: context.text.headlineMedium!.copyWith(
                    color: accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall!.copyWith(
                    color: isGreen ? c.green : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
