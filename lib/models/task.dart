import 'package:uuid/uuid.dart';

enum TaskStatus { todo, inProgress, done }

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'To-Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }

  static TaskStatus fromLabel(String value) {
    switch (value) {
      case 'In Progress':
        return TaskStatus.inProgress;
      case 'Done':
        return TaskStatus.done;
      case 'To-Do':
      default:
        return TaskStatus.todo;
    }
  }
}

class Task {
  // Reuse a single Uuid generator (works on web + mobile)
  static final Uuid _uuid = Uuid();

  // Internal id (not part of the “exactly four fields” requirement)
  final String id;

  // Required fields
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;

  // Optional dependency field
  final String? blockedById;

  const Task._({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    required this.blockedById,
  });

  factory Task({
    String? id,
    required String title,
    required String description,
    required DateTime dueDate,
    TaskStatus status = TaskStatus.todo,
    String? blockedById,
  }) {
    return Task._(
      id: id ?? _uuid.v4(), // <-- no const here
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedById: blockedById,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedById': blockedById,
    };
  }

  factory Task.fromMap(Map<String, Object?> map) {
    return Task(
      id: map['id'] as String?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      dueDate: DateTime.parse(map['dueDate'] as String),
      status: TaskStatusX.fromLabel((map['status'] as String?) ?? 'To-Do'),
      blockedById: map['blockedById'] as String?,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedById,
    bool clearBlockedBy = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedBy ? null : (blockedById ?? this.blockedById),
    );
  }
}