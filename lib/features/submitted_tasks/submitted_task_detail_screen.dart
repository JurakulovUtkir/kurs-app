import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../models/submitted_task.dart';
import '../../models/task.dart';
import '../../providers/api_provider.dart';
import '../../providers/data_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/state_views.dart';

class SubmittedTaskDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const SubmittedTaskDetailScreen({super.key, required this.id});

  @override
  ConsumerState<SubmittedTaskDetailScreen> createState() =>
      _SubmittedTaskDetailScreenState();
}

class _SubmittedTaskDetailScreenState
    extends ConsumerState<SubmittedTaskDetailScreen> {
  SubmittedTask? _item;
  Task? _task;
  final _comment = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final item =
          await ref.read(submittedTasksRepoProvider).getById(widget.id);
      Task? task = item.task;
      task ??= await ref.read(tasksRepoProvider).getById(item.taskId);
      setState(() {
        _item = item;
        _task = task;
        _comment.text = item.comment ?? '';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xatolik: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_item == null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(submittedTasksRepoProvider)
          .update(_item!.id, {'comment': _comment.text.trim()});
      ref.invalidate(submittedListProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saqlandi')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xatolik: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Topshiriq')),
      body: _loading
          ? const LoadingView()
          : _item == null
              ? const ErrorView(error: 'Ma\'lumot yo\'q')
              : _buildBody(_item!, _task),
    );
  }

  Widget _buildBody(SubmittedTask s, Task? t) {
    final correctAnswers = t?.answers ?? const [];
    final total = correctAnswers.isNotEmpty
        ? correctAnswers.length
        : s.userAnswers.length;
    var correctCount = 0;
    for (var i = 0; i < total; i++) {
      if (i < s.userAnswers.length &&
          i < correctAnswers.length &&
          s.userAnswers[i] == correctAnswers[i]) {
        correctCount++;
      }
    }
    final percent = total == 0 ? 0.0 : (correctCount * 100 / total);
    final color = percent >= 75
        ? AppColors.success
        : percent >= 50
            ? AppColors.info
            : AppColors.danger;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, color.withValues(alpha: 0.7)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              UserAvatar(name: s.student?.fullName, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.student?.fullName ?? 'Talaba',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t?.title ?? 'Vazifa',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${percent.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '$correctCount / $total',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MiniMetric(
                  label: 'Urinish',
                  value: s.attempt.toString(),
                  color: AppColors.primary,
                  icon: Icons.replay_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniMetric(
                  label: 'To\'g\'ri',
                  value: correctCount.toString(),
                  color: AppColors.success,
                  icon: Icons.check_circle_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniMetric(
                  label: 'Xato',
                  value: (total - correctCount).toString(),
                  color: AppColors.danger,
                  icon: Icons.cancel_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Javoblar taqqosi',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(total, (i) {
                  final user = i < s.userAnswers.length ? s.userAnswers[i] : '—';
                  final correct =
                      i < correctAnswers.length ? correctAnswers[i] : '—';
                  final isOk = user == correct;
                  return Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: (isOk ? AppColors.success : AppColors.danger)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (isOk ? AppColors.success : AppColors.danger)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 9,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user,
                          style: TextStyle(
                            color: isOk
                                ? AppColors.success
                                : AppColors.danger,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (!isOk)
                          Text(
                            correct,
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('To\'g\'ri',
                      style: TextStyle(
                          fontSize: 11,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(width: 16),
                  Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('Xato (to\'g\'risi pastida)',
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Komment',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              TextField(
                controller: _comment,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Talabaga izoh...',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(_saving ? 'Saqlanmoqda...' : 'Kommentni saqlash'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
