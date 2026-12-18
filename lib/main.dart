import 'package:material_ui/material_ui.dart';

import 'routing/app_router.dart';
import 'state/app_scope.dart';
import 'state/todo_controller.dart';

void main() {
  runApp(const TodoApp());
}

/// Root application widget wiring state management and routing.
class TodoApp extends StatefulWidget {
  const TodoApp({super.key, this.todoController});

  final TodoController? todoController;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final TodoController _todoController;
  late final bool _ownsTodoController;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _ownsTodoController = widget.todoController == null;
    _todoController = widget.todoController ?? TodoController();
  }

  @override
  void dispose() {
    if (_ownsTodoController) _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      todoController: _todoController,
      isDarkMode: _isDarkMode,
      onThemeToggle: () => setState(() => _isDarkMode = !_isDarkMode),
      child: MaterialApp(
        title: 'FocusList',
        debugShowCheckedModeBanner: false,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF527A55),
          scaffoldBackgroundColor: const Color(0xFFF7F7F2),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF7F7F2),
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: const CardThemeData(elevation: 0),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF91B994),
        ),
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRouter.onGenerateRoute,
        onUnknownRoute: AppRouter.onUnknownRoute,
      ),
    );
  }
}
