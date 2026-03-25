import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  final List<Task> allTasks;

  const TaskFormScreen({super.key, this.task, required this.allTasks});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _dueDate;
  late TaskStatus _status;
  String? _blockedById;

  bool _isLoading = false;

  /// Draft keys are namespaced by either:
  /// - "new" for task creation
  /// - task.id for editing drafts
  String get _draftNamespace => widget.task?.id ?? 'new';

  String _k(String suffix) => 'draft_${_draftNamespace}_$suffix';

  String get _kTitle => _k('title');
  String get _kDesc => _k('desc');
  String get _kDue => _k('due'); // ISO string
  String get _kStatus => _k('status'); // label
  String get _kBlocked => _k('blocked'); // id or ''

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
    _dueDate = widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _status = widget.task?.status ?? TaskStatus.todo;
    _blockedById = widget.task?.blockedById;

    // Load drafts for both NEW and EDIT (edit drafts are namespaced by task id)
    _loadDraft();

    _titleController.addListener(_saveDraft);
    _descriptionController.addListener(_saveDraft);
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();

    final draftTitle = prefs.getString(_kTitle);
    final draftDesc = prefs.getString(_kDesc);
    final draftDue = prefs.getString(_kDue);
    final draftStatus = prefs.getString(_kStatus);
    final draftBlocked = prefs.getString(_kBlocked);

    if (!mounted) return;

    setState(() {
      if (draftTitle != null) _titleController.text = draftTitle;
      if (draftDesc != null) _descriptionController.text = draftDesc;

      if (draftDue != null && draftDue.isNotEmpty) {
        _dueDate = DateTime.tryParse(draftDue) ?? _dueDate;
      }

      if (draftStatus != null && draftStatus.isNotEmpty) {
        _status = TaskStatusX.fromLabel(draftStatus);
      }

      if (draftBlocked != null) {
        _blockedById = draftBlocked.isEmpty ? null : draftBlocked;
      }
    });
  }

  Future<void> _saveDraft() async {
    // Always save drafts (new + edit)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTitle, _titleController.text);
    await prefs.setString(_kDesc, _descriptionController.text);
    await prefs.setString(_kDue, _dueDate.toIso8601String());
    await prefs.setString(_kStatus, _status.label);
    await prefs.setString(_kBlocked, _blockedById ?? '');
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTitle);
    await prefs.remove(_kDesc);
    await prefs.remove(_kDue);
    await prefs.remove(_kStatus);
    await prefs.remove(_kBlocked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: AppTheme.textDark,
              surface: AppTheme.cardWhite,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
      await _saveDraft();
    }
  }

  Future<void> _discardDraftAndExit() async {
    await _clearDraft();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate required 2-second delay (Create & Update)
    await Future.delayed(const Duration(seconds: 2));

    final task = Task(
      id: widget.task?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _dueDate,
      status: _status,
      blockedById: _blockedById,
    );

    await _clearDraft();

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pop(context, task);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    final otherTasks =
        widget.allTasks.where((t) => t.id != widget.task?.id).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? '✏️ Edit Task' : '✨ New Task',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        actions: [
          // Optional: makes edit-draft behavior understandable
          IconButton(
            tooltip: 'Discard',
            onPressed: _isLoading ? null : _discardDraftAndExit,
            icon: const Icon(Icons.close_rounded, color: AppTheme.textDark),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Task Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'What needs to be done? 📝',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Please enter a title' : null,
              ),

              const SizedBox(height: 20),
              _buildLabel('Description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add some details... 💭',
                ),
              ),

              const SizedBox(height: 20),
              _buildLabel('Due Date'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _isLoading ? null : _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('MMMM d, yyyy').format(_dueDate),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _buildLabel('Status'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<TaskStatus>(
                    value: _status,
                    isExpanded: true,
                    items: TaskStatus.values.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(s.label),
                      );
                    }).toList(),
                    onChanged: _isLoading
                        ? null
                        : (v) async {
                            if (v == null) return;
                            setState(() => _status = v);
                            await _saveDraft();
                          },
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _buildLabel('Blocked By (Optional)'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _blockedById,
                    isExpanded: true,
                    hint: const Text('None'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('None'),
                      ),
                      ...otherTasks.map((t) {
                        return DropdownMenuItem(
                          value: t.id,
                          child: Text(t.title),
                        );
                      }),
                    ],
                    onChanged: _isLoading
                        ? null
                        : (v) async {
                            setState(() => _blockedById = v);
                            await _saveDraft();
                          },
                  ),
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: AppTheme.textDark,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          isEditing ? 'Update Task 🌟' : 'Create Task ✨',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
    );
  }
}