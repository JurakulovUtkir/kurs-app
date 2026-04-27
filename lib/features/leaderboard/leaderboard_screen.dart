import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/rating.dart';
import '../../providers/data_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/state_views.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  static const _periods = [
    ('all', 'Hammasi'),
    ('week', 'Hafta'),
    ('month', 'Oy'),
    ('today', 'Bugun'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(ratingFilterProvider);
    final rating = ref.watch(ratingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reyting')),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _periods.map((p) {
                final selected = filter.period == p.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(p.$2),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(ratingFilterProvider.notifier)
                        .state = filter.copyWith(period: p.$1),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(ratingProvider);
                await ref.read(ratingProvider.future);
              },
              child: rating.when(
                loading: () => const ListSkeleton(itemHeight: 80),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(ratingProvider),
                ),
                data: (r) {
                  if (r.entries.isEmpty && r.top3.isEmpty) {
                    return const EmptyView(
                      title: 'Reyting bo\'sh',
                      icon: Icons.emoji_events_outlined,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    children: [
                      if (r.top3.isNotEmpty) _Top3Podium(top3: r.top3),
                      const SizedBox(height: 16),
                      const _SectionTitle('Barcha o\'rinlar'),
                      const SizedBox(height: 8),
                      ...r.entries.skip(r.top3.length).map((e) =>
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _RatingTile(entry: e),
                          )),
                    ],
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w700));
  }
}

class _Top3Podium extends StatelessWidget {
  final List<RatingEntry> top3;
  const _Top3Podium({required this.top3});

  @override
  Widget build(BuildContext context) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _PodiumPlace(entry: second, place: 2, height: 100)),
          Expanded(child: _PodiumPlace(entry: first, place: 1, height: 130)),
          Expanded(child: _PodiumPlace(entry: third, place: 3, height: 80)),
        ],
      ),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  final RatingEntry? entry;
  final int place;
  final double height;
  const _PodiumPlace({
    required this.entry,
    required this.place,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (entry == null) return SizedBox(height: height);
    final medals = ['🥇', '🥈', '🥉'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        UserAvatar(name: entry!.fullName, size: place == 1 ? 56 : 44),
        const SizedBox(height: 6),
        Text(
          entry!.fullName ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${entry!.totalBalls.toStringAsFixed(0)} ball',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(medals[place - 1], style: const TextStyle(fontSize: 24)),
              Text(
                '#$place',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RatingTile extends StatelessWidget {
  final RatingEntry entry;
  const _RatingTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          UserAvatar(name: entry.fullName, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.fullName ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                ),
                if (entry.groupName != null)
                  Text(
                    entry.groupName!,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 14, color: AppColors.warning),
                  const SizedBox(width: 2),
                  Text(
                    Fmt.compactNumber(entry.totalBalls),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Text(
                '${entry.submissions} topshiriq',
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
