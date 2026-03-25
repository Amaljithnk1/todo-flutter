import 'package:uuid/uuid.dart';

enum TaskStatus { todo, inProgress, done }

extension TaskStatusExtension on TaskStatus {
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

  static TaskStatus fromString(String value) {
    switch (value) {
      case 'In Progress':
        return TaskStatus.inProgress;
      case 'Done':
        return TaskStatus.done;
      default:
        return TaskStatus.todo;
    }
  }
}

class Task {
  final String id;
  String title;
  String description;
  DateTime dueDate;
  TaskStatus status;
  String? blockedById;
  bool isRecurring;
  String? recurringType;
  int sortOrder;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.status = TaskStatus.todo,
    this.blockedById,
    this.isRecurring = false,
    this.recurringType,
    this.sortOrder = 0,
  }) : id = id ?? const Uuid().v4();

  bool get isBlocked => blockedById != null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedById': blockedById,
      'isRecurring': isRecurring ? 1 : 0,
      'recurringType': recurringType,
      'sortOrder': sortOrder,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dueDate: DateTime.parse(map['dueDate']),
      status: TaskStatusExtension.fromString(map['status']),
      blockedById: map['blockedById'],
      isRecurring: map['isRecurring'] == 1,
      recurringType: map['recurringType'],
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedById,
    bool? isRecurring,
    String? recurringType,
    int? sortOrder,
    bool clearBlockedBy = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedBy ? null : (blockedById ?? this.blockedById),
      isRecurring: isRecurring ?? this.isRecurring,
      recurringType: recurringType ?? this.recurringType,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}