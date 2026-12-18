# FocusList — 2-Screen Flutter Todo App

A simple, animated 2-screen Flutter todo application with light and dark themes. It demonstrates **theme setting**, **routing**, **animation**, **state management**, and **navigation**.

## Screens & Demo Flow

1. **Screen 1 — Todo List (`TodoListScreen`, route `/`)**
   - Light/dark theme toggle, task count, and animated progress bar.
   - Interactive task rows with animated completion, tap-to-edit, and delete with **Undo**.
2. **Screen 2 — Add / Edit Task (`TaskFormScreen`, route `/task`)**
   - Reached via a named route with typed arguments (`TaskFormArgs(todoId: ...)`).
   - Handles adding and editing a task with a required title and optional notes.

### 1-Minute Recording Flow
1. **Add**: Tap **Add task**, enter a title and optional notes, then tap **Create Task**.
2. **Mark Done**: Tap the task's checkbox to toggle completion and observe the animated strike-through and progress bar update.
3. **Delete with Undo**: Swipe left on a task (or tap its delete icon) and tap **UNDO** to restore it.
4. **Theme**: Tap the moon or sun icon in the app bar to switch themes.
5. **Edit**: Tap a task row to open Screen 2, change its details, and tap **Save Changes**.

## Architecture

- **Routing & Navigation** (`lib/routing/app_router.dart`): Named routes (`/` and `/task`), typed `TaskFormArgs`, `onGenerateRoute`, and `onUnknownRoute` fallback.
- **Animation**: Custom `PageRouteBuilder` slide+fade transitions, `AnimatedSwitcher` and `AnimatedDefaultTextStyle` on task rows, `TweenAnimationBuilder` on the progress bar, and `Dismissible` swipe-to-delete.
- **State Management** (`lib/state/todo_controller.dart`, `lib/state/app_scope.dart`): Dependency-free `ChangeNotifier` controller exposed via `InheritedWidget` (`AppScope`) and consumed selectively with `ListenableBuilder`.

## Running & Testing

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## AI Usage & Justification

- **Tools Used**: Antigravity AI coding assistant.
- **How AI Was Used**: AI helped write the Flutter and Dart code for the project, including the screens, navigation, state management, animations, and tests.
- **Justification**: My goal is to learn mobile development concepts and how a mobile app is structured. I used AI to handle much of the Flutter and Dart coding so I could focus on those concepts instead of on Dart syntax and implementation details.
