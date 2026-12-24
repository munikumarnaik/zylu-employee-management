import 'package:material_ui/material_ui.dart';

import '../state/employee_controller.dart';
import '../theme/app_theme.dart';

class FilterBar extends StatefulWidget {
  const FilterBar({super.key, required this.controller});

  final EmployeeController controller;

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  late final _search = TextEditingController(text: widget.controller.query);

  EmployeeController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncSearchText);
  }

  @override
  void dispose() {
    _controller.removeListener(_syncSearchText);
    _search.dispose();
    super.dispose();
  }

  /// Empties the field when filters are cleared from elsewhere.
  void _syncSearchText() {
    if (_search.text != _controller.query) _search.text = _controller.query;
  }

  @override
  Widget build(BuildContext context) {
    final search = TextField(
      controller: _search,
      onChanged: (value) => _controller.query = value,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search name, title, email or code',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _controller.query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => _controller.query = '',
              ),
      ),
    );

    final department = _MenuPill<String?>(
      tooltip: 'Filter by department',
      label: _controller.department ?? 'All departments',
      value: _controller.department,
      options: {
        null: 'All departments',
        for (final name in _controller.departments) name: name,
      },
      onSelected: (value) => _controller.department = value,
    );

    final sort = _MenuPill<SortOption>(
      tooltip: 'Sort employees',
      label: 'Sort: ${_controller.sort.label}',
      value: _controller.sort,
      options: {for (final option in SortOption.values) option: option.label},
      onSelected: (value) => _controller.sort = value,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            children: [
              search,
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: department),
                  const SizedBox(width: 12),
                  Expanded(child: sort),
                ],
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: search),
            const SizedBox(width: 12),
            SizedBox(width: 190, child: department),
            const SizedBox(width: 12),
            SizedBox(width: 210, child: sort),
          ],
        );
      },
    );
  }
}

class _MenuPill<T> extends StatelessWidget {
  const _MenuPill({
    required this.tooltip,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
  });

  final String tooltip;
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Menu items carry an index because PopupMenuButton treats a null value as
    // "dismissed", and null is a real choice here ("All departments").
    final keys = options.keys.toList();

    return PopupMenuButton<int>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      borderRadius: BorderRadius.circular(12),
      onSelected: (index) => onSelected(keys[index]),
      itemBuilder: (context) => [
        for (final (index, key) in keys.indexed)
          PopupMenuItem(
            value: index,
            child: Row(
              children: [
                Expanded(
                  child: Text(options[key]!, style: context.text.bodyMedium),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: key == value ? c.ink : Colors.transparent,
                ),
              ],
            ),
          ),
      ],
      child: Ink(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: c.muted),
          ],
        ),
      ),
    );
  }
}
