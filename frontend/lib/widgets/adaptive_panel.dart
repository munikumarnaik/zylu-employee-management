import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const double phoneBreakpoint = 640;

/// Shows [child] as a bottom sheet on phones and a centred dialog elsewhere.
Future<T?> showAdaptivePanel<T>(
  BuildContext context, {
  required Widget child,
  bool dismissible = true,
}) {
  final colors = context.colors;

  if (MediaQuery.sizeOf(context).width < phoneBreakpoint) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    builder: (context) => Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: child,
      ),
    ),
  );
}
