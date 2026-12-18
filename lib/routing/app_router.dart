import 'package:material_ui/material_ui.dart';

import '../screens/task_form_screen.dart';
import '../screens/todo_list_screen.dart';

/// Named route constants for the 2-screen application.
abstract final class AppRoutes {
  static const String home = '/';
  static const String todoNew = '/todo/new';
  static const String taskForm = '/task';

  static String todoDetail(String id) => '/todo/${Uri.encodeComponent(id)}';
}

/// Typed navigation arguments for [TaskFormScreen].
@immutable
class TaskFormArgs {
  const TaskFormArgs({this.todoId});

  /// Non-null when editing an existing task; null when creating a new task.
  final String? todoId;
}

/// Centralized route generator with custom animated page transitions.
abstract final class AppRouter {
  static const String _todoPrefix = '/todo/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name;
    if (name == AppRoutes.home) {
      return _buildFadeRoute(
        const TodoListScreen(),
        settings,
      );
    }

    if (name == AppRoutes.todoNew) {
      return _buildSlideFadeRoute(
        const TaskFormScreen(),
        settings,
      );
    }

    if (name != null && name.startsWith(_todoPrefix)) {
      final rawId = name.substring(_todoPrefix.length);
      if (rawId.isNotEmpty) {
        return _buildSlideFadeRoute(
          TaskFormScreen(todoId: Uri.decodeComponent(rawId)),
          settings,
        );
      }
    }

    if (name == AppRoutes.taskForm) {
      final args = settings.arguments is TaskFormArgs
          ? settings.arguments as TaskFormArgs
          : null;
      return _buildSlideFadeRoute(
        TaskFormScreen(todoId: args?.todoId),
        settings,
      );
    }

    return onUnknownRoute(settings);
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return _buildFadeRoute(
      Scaffold(
        appBar: AppBar(title: const Text('Route Not Found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_rounded, size: 56),
                const SizedBox(height: 16),
                Text(
                  'Unknown route: ${settings.name ?? "none"}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) => FilledButton(
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.home,
                        (route) => false,
                      );
                    },
                    child: const Text('Back to Tasks'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      settings,
    );
  }

  static PageRouteBuilder<T> _buildFadeRoute<T>(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }

  static PageRouteBuilder<T> _buildSlideFadeRoute<T>(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final slideOffset = Tween<Offset>(
          begin: const Offset(0.08, 0.04),
          end: Offset.zero,
        ).animate(curved);

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: slideOffset,
            child: child,
          ),
        );
      },
    );
  }
}
