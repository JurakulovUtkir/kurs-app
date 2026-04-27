import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/task.dart';
import '../../providers/data_providers.dart';
import '../../widgets/state_views.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksListProvider);
    final groups = ref.watch(allGroupsProvider);
    final filter = ref.watch(tasksFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Vazifalar')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/tasks/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yangi vazifa'),
      ),
      body: Column(
        children: [
          groups.maybeWhen(
            data: (gs) => SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Hammasi'),
                      selected: filter.groupId == null,
                      onSelected: (_) =>
                          ref.read(tasksFilterProvider.notifier).state = filter
                              .copyWith(clearGroup: true),
                    ),
                  ),
                  ...gs.map(
                    (g) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(g.name),
                        selected: filter.groupId == g.id,
                        onSelected: (_) =>
                            ref.read(tasksFilterProvider.notifier).state =
                                filter.copyWith(groupId: g.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(tasksListProvider);
                await ref.read(tasksListProvider.future);
              },
              child: tasks.when(
                loading: () => const ListSkeleton(itemHeight: 120),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(tasksListProvider),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return EmptyView(
                      title: 'Vazifa yo\'q',
                      icon: Icons.assignment_rounded,
                      action: FilledButton.icon(
                        onPressed: () => context.go('/tasks/new'),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Yangi vazifa'),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _TaskCard(
                      task: list[i],
                      groupName: _findGroupName(
                        groups.valueOrNull,
                        list[i].groupId,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _findGroupName(List? groups, String groupId) {
    if (groups == null) return null;
    for (final g in groups) {
      if (g.id == groupId) return g.name as String;
    }
    return null;
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final String? groupName;
  const _TaskCard({required this.task, this.groupName});

  @override
  Widget build(BuildContext context) {
    final passed = task.isDeadlinePassed;
    return InkWell(
      onTap: () => context.go('/tasks/${task.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (passed ? AppColors.danger : AppColors.success)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.assignment_rounded,
                    color: passed ? AppColors.danger : AppColors.success,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (groupName != null)
                        Text(
                          groupName!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${task.count} savol',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                task.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  passed ? Icons.event_busy_rounded : Icons.schedule_rounded,
                  size: 13,
                  color: passed ? AppColors.danger : AppColors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  Fmt.relative(task.deadline),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: passed ? AppColors.danger : AppColors.success,
                  ),
                ),
                const Spacer(),
                if (task.submittedTasksCount > 0) ...[
                  const Icon(
                    Icons.fact_check_rounded,
                    size: 13,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${task.submittedTasksCount} topshiriq',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
