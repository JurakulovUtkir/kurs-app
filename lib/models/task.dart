class Task {
  final String id;
  final String groupId;
  final String title;
  final String? description;
  final int count;
  final List<String> answers;
  final DateTime? deadline;
  final int submittedTasksCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Task({
    required this.id,
    required this.groupId,
    required this.title,
    this.description,
    required this.count,
    required this.answers,
    this.deadline,
    this.submittedTasksCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        groupId: json['group_id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String?,
        count: (json['count'] as num?)?.toInt() ?? 0,
        answers: (json['answers'] as List?)?.cast<String>() ?? const [],
        deadline: _parse(json['deadline']),
        submittedTasksCount:
            (json['submitted_tasks_count'] as num?)?.toInt() ?? 0,
        createdAt: _parse(json['created_at']),
        updatedAt: _parse(json['updated_at']),
      );

  bool get isDeadlinePassed =>
      deadline != null && deadline!.isBefore(DateTime.now());

  static DateTime? _parse(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());
}
