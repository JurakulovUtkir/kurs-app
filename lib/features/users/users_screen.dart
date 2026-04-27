import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/user.dart';
import '../../models/user_role.dart';
import '../../providers/data_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/state_views.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(usersListProvider);
    final filter = ref.watch(usersFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Foydalanuvchilar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Ism yoki Telegram ID',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(usersFilterProvider.notifier).state = filter
                              .copyWith(search: '');
                        },
                      ),
              ),
              onSubmitted: (v) {
                ref.read(usersFilterProvider.notifier).state = filter.copyWith(
                  search: v,
                );
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _RoleChip(
                  label: 'Hammasi',
                  selected: filter.role == null,
                  onTap: () => ref.read(usersFilterProvider.notifier).state =
                      filter.copyWith(clearRole: true),
                ),
                const SizedBox(width: 8),
                ...UserRole.all.where((r) => r != UserRole.user).map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _RoleChip(
                      label: Fmt.roleLabel(r.value),
                      color: AppColors.roleColor(r.value),
                      selected: filter.role == r.value,
                      onTap: () =>
                          ref.read(usersFilterProvider.notifier).state = filter
                              .copyWith(role: r.value),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(usersListProvider);
                await ref.read(usersListProvider.future);
              },
              child: users.when(
                loading: () => const ListSkeleton(),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(usersListProvider),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyView(
                      title: 'Foydalanuvchi topilmadi',
                      subtitle: 'Filterni o\'zgartirib ko\'ring',
                      icon: Icons.person_search_rounded,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _UserCard(user: list[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;
  const _RoleChip({
    required this.label,
    this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c : c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : c,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final isActive = user.status == 'member';
    return InkWell(
      onTap: () => context.go('/users/${user.id}'),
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
            UserAvatar(name: user.fullName, roleForColor: user.role),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.fullName ?? 'Noma\'lum',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            Fmt.statusLabel(user.status),
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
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
                          color: AppColors.roleColor(
                            user.role,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          Fmt.roleLabel(user.role),
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.roleColor(user.role),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (user.group != null)
                        Expanded(
                          child: Text(
                            user.group!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (user.totalBalls > 0 || user.currentStreak > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (user.totalBalls > 0) ...[
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            Fmt.compactNumber(user.totalBalls),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (user.currentStreak > 0) ...[
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 12,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${user.currentStreak} kun',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
