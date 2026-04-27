import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/submitted_task.dart';
import '../../providers/data_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/state_views.dart';

class SubmittedTasksScreen extends ConsumerWidget {
  const SubmittedTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(submittedListProvider);
    final filter = ref.watch(submittedFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Topshirilganlar'),
        actions: [
          if (filter.taskId != null || filter.studentId != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_rounded),
              onPressed: () {
                ref.read(submittedFilterProvider.notifier).state =
                    const SubmittedFilter();
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(submittedListProvider);
          await ref.read(submittedListProvider.future);
        },
        child: list.when(
          loading: () => const ListSkeleton(itemHeight: 100),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(submittedListProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyView(
                title: 'Topshiriqlar yo\'q',
                icon: Icons.fact_check_rounded,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _SubmittedCard(item: items[i]),
            );
          },
        ),
      ),
    );
  }
}

class _SubmittedCard extends StatelessWidget {
  final SubmittedTask item;
  const _SubmittedCard({required this.item});

  Color _resultColor(num? r) {
    if (r == null) return AppColors.warning;
    final p = r.toDouble();
    if (p >= 75) return AppColors.success;
    if (p >= 50) return AppColors.info;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final color = _resultColor(item.result);
    return InkWell(
      onTap: () => context.go('/submitted/${item.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            UserAvatar(name: item.student?.fullName, roleForColor: 'student'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.student?.fullName ?? 'Talaba',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.task?.title ?? 'Vazifa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Urinish ${item.attempt}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        Fmt.relative(item.createdAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.result?.toStringAsFixed(0) ?? '—',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  if (item.result != null)
                    Text(
                      '%',
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
