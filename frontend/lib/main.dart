import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'data/employee_api.dart';
import 'screens/directory_screen.dart';
import 'state/employee_controller.dart';
import 'theme/app_theme.dart';

void main() => runApp(ZyluApp(api: EmployeeApi(baseUrl: apiUrl)));

class ZyluApp extends StatefulWidget {
  const ZyluApp({super.key, required this.api});

  final EmployeeApi api;

  @override
  State<ZyluApp> createState() => _ZyluAppState();
}

class _ZyluAppState extends State<ZyluApp> {
  late final _controller = EmployeeController(widget.api);
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleTheme(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    setState(() => _themeMode = isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zylu Employees',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: _themeMode,
      home: Builder(
        builder: (context) => DirectoryScreen(
          controller: _controller,
          onToggleTheme: () => _toggleTheme(context),
        ),
      ),
    );
  }
}
