import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/api_provider.dart';
import '../../providers/data_providers.dart';
import '../../widgets/state_views.dart';

class GroupFormScreen extends ConsumerStatefulWidget {
  final String? id;
  const GroupFormScreen({super.key, this.id});

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  bool _saving = false;
  bool _loading = false;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final g = await ref.read(groupsRepoProvider).getById(widget.id!);
      _name.text = g.name;
      _desc.text = g.description ?? '';
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(groupsRepoProvider);
      if (_isEdit) {
        await repo.update(widget.id!, {
          'name': _name.text.trim(),
          'description': _desc.text.trim(),
        });
      } else {
        await repo.create(name: _name.text.trim(), description: _desc.text.trim());
      }
      ref.invalidate(groupsListProvider);
      ref.invalidate(allGroupsProvider);
      if (!mounted) return;
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Yangilandi' : 'Yaratildi')),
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Guruhni tahrirlash' : 'Yangi guruh'),
      ),
      body: _loading
          ? const LoadingView()
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nomi *',
                      hintText: 'Masalan: IELTS Foundation',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nom kerak' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _desc,
                    decoration: const InputDecoration(
                      labelText: 'Tavsif',
                      hintText: 'Qisqacha tavsif',
                    ),
                    maxLines: 3,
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
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_saving
                          ? 'Saqlanmoqda...'
                          : (_isEdit ? 'Yangilash' : 'Yaratish')),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
