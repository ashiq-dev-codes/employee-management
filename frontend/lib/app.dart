import 'package:corextra/corextra.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The MaterialApp: themes, debug tools and the one page.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      builder: (context, child) => GestureDetector(
        // Tapping outside the search field closes the keyboard, on every page.
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: CorextraDevToolsOverlay(
          enabled: AppConfig.isDevToolsEnabled,
          child: child!,
        ),
      ),
      home: const EmployeeListPage(),
    );
  }
}
