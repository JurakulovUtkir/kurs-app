import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/group.dart';
import '../../providers/api_provider.dart';
import '../../providers/data_providers.dart';
import '../../widgets/state_views.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String? id;
  const TaskFormScreen({super.key, this.id});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  String? _groupId;
  int _count = 10;
  List<String> _answers = List.filled(10, 'A');
  DateTime _deadline = DateTime.now().add(const Duration(days: 3));
  bool _saving = false;
  bool _loading = false;

  bool get _isEdit => widget.id != null;
  static const _options = ['A', 'B', 'C', 'D', 'E'];

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final t = await ref.read(tasksRepoProvider).getById(widget.id!);
      _title.text = t.title;
      _desc.text = t.description ?? '';
      _groupId = t.groupId;
      _count = t.count;
      _answers = List<String>.from(t.answers);
      while (_answers.length < _count) {
        _answers.add('A');
      }
      _deadline = t.deadline ?? _deadline;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _setCount(int c) {
    setState(() {
      _count = c.clamp(1, 100);
      if (_answers.length < _count) {
        _answers.addAll(List.filled(_count - _answers.length, 'A'));
      } else if (_answers.length > _count) {
        _answers = _answers.sublist(0, _count);
      }
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (t == null) return;
    setState(() {
      _deadline = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_groupId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Guruh tanlang')));
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(tasksRepoProvider);
      if (_isEdit) {
        await repo.update(widget.id!, {
          'title': _title.text.trim(),
          'description': _desc.text.trim(),
          'group_id': _groupId,
          'count': _count,
          'answers': _answers,
          'deadline': _deadline.toIso8601String(),
        });
      } else {
        await repo.create(
          groupId: _groupId!,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          count: _count,
          answers: _answers,
          deadline: _deadline,
        );
      }
      ref.invalidate(tasksListProvider);
      if (!mounted) return;
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Yangilandi' : 'Yaratildi')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Xatolik: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(allGroupsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Vazifani tahrirlash' : 'Yangi vazifa'),
      ),
      body: _loading
          ? const LoadingView()
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Sarlavha *',
                      hintText: 'Masalan: Algebra 1-test',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Sarlavha kerak'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _desc,
                    decoration: const InputDecoration(
                      labelText: 'Tavsif',
                      hintText: 'Qisqacha izoh',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  groups.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text('Guruhlar yuklanmadi: $e'),
                    data: (gs) => DropdownButtonFormField<String>(
                      initialValue:
                          _groupId != null && gs.any((g) => g.id == _groupId)
                          ? _groupId
                          : null,
                      decoration: const InputDecoration(labelText: 'Guruh *'),
                      items: gs
                          .map<DropdownMenuItem<String>>(
                            (Group g) => DropdownMenuItem<String>(
                              value: g.id,
                              child: Text(g.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _groupId = v),
                      validator: (v) => v == null ? 'Guruh tanlang' : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Deadline',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Fmt.dateTime(_deadline),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Text(
                        'Savollar soni',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton.filledTonal(
                        onPressed: () => _setCount(_count - 1),
                        icon: const Icon(Icons.remove, size: 16),
                      ),
                      Container(
                        width: 50,
                        alignment: Alignment.center,
                        child: Text(
                          _count.toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => _setCount(_count + 1),
                        icon: const Icon(Icons.add, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Javob kaliti',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Har bir savol uchun to\'g\'ri javobni belgilang',
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(_count, (i) {
                            return _AnswerCell(
                              index: i,
                              value: _answers[i],
                              onChanged: (v) => setState(() => _answers[i] = v),
                              options: _options,
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(
                        _saving
                            ? 'Saqlanmoqda...'
                            : (_isEdit ? 'Yangilash' : 'Yaratish'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AnswerCell extends StatelessWidget {
  final int index;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  const _AnswerCell({
    required this.index,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Text(
            '${index + 1}',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isDense: true,
                isExpanded: true,
                items: options
                    .map(
                      (o) => DropdownMenuItem(
                        value: o,
                        child: Text(
                          o,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
