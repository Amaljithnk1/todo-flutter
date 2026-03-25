// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../database/database_helper.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/mascot.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  List<Task> _filtered = [];

  String _searchQuery = '';
  TaskStatus? _statusFilter;

  bool _isLoading = true;

  // Mascot + celebration
  bool _celebratingDone = false;

  // Debounce
  DateTime? _lastSearchTime;

  // Prevent double-tap updates on status chip + show loading state per card
  final Set<String> _statusUpdatingIds = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();
    if (!mounted) return;
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _filtered = _tasks.where((t) {
        final matchesSearch = _searchQuery.isEmpty ||
            t.title.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesStatus =
            _statusFilter == null || t.status == _statusFilter;
        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    _lastSearchTime = DateTime.now();
    final capturedTime = _lastSearchTime;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      if (_lastSearchTime == capturedTime) {
        setState(() => _searchQuery = query.trim());
        _applyFilters();
      }
    });
  }

  Task? _getBlockingTask(Task task) {
    final id = task.blockedById;
    if (id == null) return null;
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  int get _blockedCount {
    int count = 0;
    for (final t in _tasks) {
      final blocker = _getBlockingTask(t);
      if (blocker != null && blocker.status != TaskStatus.done) count++;
    }
    return count;
  }

  MascotMood get _mascotMood {
    if (_celebratingDone) return MascotMood.celebrate;
    if (_blockedCount > 0) return MascotMood.worried;
    return MascotMood.welcome;
  }

  String _mascotMessage({
    required int completed,
    required int total,
    required int blocked,
  }) {
    if (_celebratingDone) return 'Nice! Task completed!';
    if (blocked > 0) return '$blocked task(s) blocked';
    if (total == 0) return 'Create your first task ✨';
    if (completed == total) return 'All done for today!';
    return 'Let’s get things done!';
  }

  Future<void> _deleteTask(String id) async {
    await DatabaseHelper.instance.deleteTask(id);
    await _loadTasks();
  }

  Future<void> _updateStatus(Task task, TaskStatus newStatus) async {
    // prevent spamming updates
    if (_statusUpdatingIds.contains(task.id)) return;

    setState(() => _statusUpdatingIds.add(task.id));

    try {
      // simulate 2s delay on ALL updates (per assignment)
      await Future.delayed(const Duration(seconds: 2));

      final updated = task.copyWith(status: newStatus);
      await DatabaseHelper.instance.updateTask(updated);

      if (!mounted) return;

      if (newStatus == TaskStatus.done) {
        setState(() => _celebratingDone = true);
        await Future.delayed(const Duration(milliseconds: 1600));
        if (!mounted) return;
        setState(() => _celebratingDone = false);
      }

      await _loadTasks();
    } finally {
      if (mounted) {
        setState(() => _statusUpdatingIds.remove(task.id));
      }
    }
  }

  Future<void> _navigateToForm({Task? task}) async {
    final result = await Navigator.push<Task>(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            TaskFormScreen(task: task, allTasks: _tasks),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
      ),
    );

    if (result != null) {
      // create/update is handled here; TaskForm already simulates 2s
      if (task != null) {
        await DatabaseHelper.instance.updateTask(result);
      } else {
        await DatabaseHelper.instance.createTask(result);
      }
      await _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount =
        _tasks.where((t) => t.status == TaskStatus.done).length;
    final totalCount = _tasks.length;
    final blockedCount = _blockedCount;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(
              completed: completedCount,
              total: totalCount,
              blocked: blockedCount,
            ),
            _buildSearchAndFilter(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primary,
                      ),
                    )
                  : _filtered.isEmpty
                      ? _buildEmptyState()
                      : _buildTaskList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_rounded, color: AppTheme.textDark),
        label: Text(
          'New Task',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textDark,
                fontWeight: FontWeight.w700,
              ),
        ),
      ).animate().scale(delay: 500.ms),
    );
  }

  Widget _buildHeader({
    required int completed,
    required int total,
    required int blocked,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hey there! 👋',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  'My Tasks',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 8),
                if (total > 0)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$completed of $total done!',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : completed / total,
                          backgroundColor: AppTheme.primary.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.accent,
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Mascot + bubble (state-driven)
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Mascot(
                mood: _mascotMood,
                showConfetti: _celebratingDone,
                size: 160,
              ),
              Positioned(
                top: -6,
                left: -56,
                child: SpeechBubble(
                  text: _mascotMessage(
                    completed: completed,
                    total: total,
                    blocked: blocked,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          TextField(
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search tasks... 🔍',
              prefixIcon:
                  const Icon(Icons.search_rounded, color: AppTheme.primary),
              filled: true,
              fillColor: AppTheme.cardWhite,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', null),
                const SizedBox(width: 8),
                ...TaskStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildFilterChip(s.label, s),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, TaskStatus? status) {
    final isSelected = _statusFilter == status;
    return GestureDetector(
      onTap: () {
        setState(() => _statusFilter = status);
        _applyFilters();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.textDark : AppTheme.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: _filtered.length,
      itemBuilder: (context, index) {
        final task = _filtered[index];
        final blockingTask = _getBlockingTask(task);

        return TaskCard(
          task: task,
          blockingTask: blockingTask,
          isUpdating: _statusUpdatingIds.contains(task.id),
          highlightQuery: _searchQuery, // <-- ONLY change for highlight stretch goal
          onTap: () => _navigateToForm(task: task),
          onDelete: () => _deleteTask(task.id),
          onStatusChange: (status) => _updateStatus(task, status),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: AppTheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _statusFilter != null
                ? 'No tasks found! 🔍'
                : 'No tasks yet!\nTap + to add one 🌟',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }
}