import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import 'custom_buttons.dart';

Future<void> showAddTaskSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _AddTaskSheet(),
  );
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _minutes = 25;
  TaskPriority _priority = TaskPriority.medium;
  TaskCategory _category = TaskCategory.work;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final seconds = _minutes * 60;
    if (seconds <= 0) return;
    await context.read<TaskProvider>().addTask(
          title: _titleCtrl.text,
          description: _descCtrl.text,
          durationSeconds: seconds,
          priority: _priority,
          category: _category,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xE61E293B)
                  : Colors.white.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(color: isDark ? AppColors.strokeDark : AppColors.strokeLight),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 12, 24, 20 + bottom),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        Text(
                          'New focus task',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _titleCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: _fieldDeco(context, 'Title', 'What are you focusing on?'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Title is required';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 2,
                          decoration: _fieldDeco(context, 'Description', 'Optional context'),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Duration',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: _minutes > 5
                                  ? () => setState(() => _minutes = (_minutes - 5).clamp(5, 180))
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Expanded(
                              child: Text(
                                '$_minutes min',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: _minutes < 180
                                  ? () => setState(() => _minutes = (_minutes + 5).clamp(5, 180))
                                  : null,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                        Slider(
                          value: _minutes.toDouble(),
                          min: 5,
                          max: 180,
                          divisions: 35,
                          activeColor: AppColors.accent,
                          label: '$_minutes min',
                          onChanged: (v) => setState(() => _minutes = v.round()),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Priority',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: TaskPriority.values.map((p) {
                            final selected = _priority == p;
                            return ChoiceChip(
                              label: Text(p.label),
                              selected: selected,
                              onSelected: (_) => setState(() => _priority = p),
                              selectedColor: AppColors.accent.withValues(alpha: 0.35),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Category',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: TaskCategory.values.map((c) {
                            final selected = _category == c;
                            return FilterChip(
                              label: Text(c.label),
                              selected: selected,
                              onSelected: (_) => setState(() => _category = c),
                              selectedColor: AppColors.secondaryAccent.withValues(alpha: 0.3),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 28),
                        PrimaryGradientButton(
                          label: 'Create task',
                          icon: Icons.add_task_rounded,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDeco(BuildContext context, String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
