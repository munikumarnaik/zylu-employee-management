import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/employee_api.dart';
import '../models/employee.dart';
import '../state/employee_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/adaptive_panel.dart';
import '../widgets/employee_card.dart';
import '../widgets/employee_details.dart';
import '../widgets/employee_form.dart';
import '../widgets/filter_bar.dart';
import '../widgets/message_view.dart';
import '../widgets/summary_tiles.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({
    super.key,
    required this.controller,
    required this.onToggleTheme,
  });

  final EmployeeController controller;
  final VoidCallback onToggleTheme;

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  static const double _maxContentWidth = 1240;

  EmployeeController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([Employee? employee]) async {
    final saved = await showAdaptivePanel<Employee>(
      context,
      // A stray tap outside must not throw away typed input.
      dismissible: false,
      child: EmployeeForm(controller: _controller, employee: employee),
    );
    if (saved == null || !mounted) return;
    _notify(employee == null ? '${saved.name} added' : '${saved.name} updated');
  }

  Future<void> _openDetails(Employee employee) async {
    final action = await showAdaptivePanel<DetailsAction>(
      context,
      child: EmployeeDetails(employee: employee),
    );
    if (!mounted) return;
    switch (action) {
      case DetailsAction.edit:
        await _openForm(employee);
      case DetailsAction.delete:
        await _confirmDelete(employee);
      case null:
        break;
    }
  }

  Future<void> _confirmDelete(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${employee.name}?', style: context.text.titleLarge),
        content: Text(
          'This permanently removes their record. To keep it, edit the '
          'employee and mark them inactive instead.',
          style: context.text.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _controller.delete(employee.id);
      if (mounted) _notify('${employee.name} deleted');
    } on ApiException catch (e) {
      if (mounted) _notify(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width < phoneBreakpoint;
    final gutter = math.max(
      isPhone ? 16.0 : 32.0,
      (width - _maxContentWidth) / 2,
    );

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        floatingActionButton: isPhone && _controller.hasData
            ? FloatingActionButton.extended(
                backgroundColor: context.colors.ink,
                foregroundColor: context.colors.surface,
                onPressed: _openForm,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add employee'),
              )
            : null,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _controller.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    isPhone ? 16 : 32,
                    gutter,
                    24,
                  ),
                  sliver: SliverToBoxAdapter(child: _header(context, isPhone)),
                ),
                ..._body(context, gutter, isPhone),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isPhone) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Zylu', style: context.text.bodySmall),
              Text(
                'Employees',
                style: isPhone
                    ? context.text.headlineSmall
                    : context.text.headlineMedium,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: isDark ? 'Use light theme' : 'Use dark theme',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: _controller.isLoading ? null : _controller.load,
          icon: const Icon(Icons.refresh_rounded),
        ),
        if (!isPhone) ...[
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _controller.hasData ? _openForm : null,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Add employee'),
          ),
        ],
      ],
    );
  }

  List<Widget> _body(BuildContext context, double gutter, bool isPhone) {
    if (!_controller.hasData) {
      final error = _controller.error;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: error == null
              ? const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Loading employees',
                  ),
                )
              : MessageView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Employees could not be loaded',
                  message: error,
                  actionLabel: 'Try again',
                  onAction: _controller.load,
                ),
        ),
      ];
    }

    final employees = _controller.visibleEmployees;
    final padding = EdgeInsets.symmetric(horizontal: gutter);

    return [
      SliverPadding(
        padding: padding,
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_controller.error case final error?) ...[
                _RefreshError(message: error, onRetry: _controller.load),
                const SizedBox(height: 16),
              ],
              SummaryTiles(controller: _controller),
              const SizedBox(height: 20),
              FilterBar(controller: _controller),
              const SizedBox(height: 8),
              _resultCount(context, employees.length),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      if (employees.isEmpty)
        SliverToBoxAdapter(child: _emptyState())
      else
        SliverPadding(
          // Room at the bottom so the phone button never covers the last card.
          padding: padding.copyWith(bottom: isPhone ? 104 : 48),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              // Grow with the user's text size so nothing is clipped.
              mainAxisExtent: math.max(
                EmployeeCard.height,
                MediaQuery.textScalerOf(context).scale(EmployeeCard.height),
              ),
            ),
            itemCount: employees.length,
            itemBuilder: (context, index) => EmployeeCard(
              key: ValueKey(employees[index].id),
              employee: employees[index],
              onTap: () => _openDetails(employees[index]),
            ),
          ),
        ),
    ];
  }

  Widget _resultCount(BuildContext context, int shown) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Showing $shown of ${_controller.summary.total}',
              style: context.text.bodySmall,
            ),
          ),
          if (_controller.isFiltered)
            TextButton(
              onPressed: _controller.clearFilters,
              child: const Text('Clear filters'),
            ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return _controller.isFiltered
        ? MessageView(
            icon: Icons.search_off_rounded,
            title: 'No matching employees',
            message: 'Try a different search or remove a filter.',
            actionLabel: 'Show everyone',
            onAction: _controller.clearFilters,
          )
        : MessageView(
            icon: Icons.group_add_outlined,
            title: 'No employees yet',
            message: 'Add the first person to start your directory.',
            actionLabel: 'Add employee',
            onAction: _openForm,
          );
  }
}

class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: error),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'This list may be out of date. $message',
              style: context.text.bodyMedium,
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
