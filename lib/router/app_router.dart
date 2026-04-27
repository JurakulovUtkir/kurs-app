import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/groups/group_form_screen.dart';
import '../features/groups/groups_screen.dart';
import '../features/leaderboard/leaderboard_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/submitted_tasks/submitted_task_detail_screen.dart';
import '../features/submitted_tasks/submitted_tasks_screen.dart';
import '../features/tasks/task_detail_screen.dart';
import '../features/tasks/task_form_screen.dart';
import '../features/tasks/tasks_screen.dart';
import '../features/users/user_detail_screen.dart';
import '../features/users/users_screen.dart';
import '../widgets/shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (_, _) => const UsersScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    UserDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/groups',
            builder: (_, _) => const GroupsScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const GroupFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, s) => GroupFormScreen(id: s.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: '/tasks',
            builder: (_, _) => const TasksScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const TaskFormScreen()),
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    TaskDetailScreen(id: s.pathParameters['id']!),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (_, s) => TaskFormScreen(id: s.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: '/submitted',
            builder: (_, _) => const SubmittedTasksScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    SubmittedTaskDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/leaderboard',
            builder: (_, _) => const LeaderboardScreen(),
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: 12),
              Text(
                'Sahifa topilmadi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(state.uri.toString()),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Bosh sahifa'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
