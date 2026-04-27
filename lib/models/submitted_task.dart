import 'task.dart';
import 'user.dart';

class SubmittedTask {
  final String id;
  final String taskId;
  final String studentId;
  final List<String> userAnswers;
  final int attempt;
  final num? result;
  final String? comment;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Task? task;
  final User? student;

  SubmittedTask({
    required this.id,
    required this.taskId,
    required this.studentId,
    required this.userAnswers,
    this.attempt = 1,
    this.result,
    this.comment,
    this.createdAt,
    this.updatedAt,
    this.task,
    this.student,
  });

  factory SubmittedTask.fromJson(Map<String, dynamic> json) => SubmittedTask(
        id: json['id'] as String,
        taskId: json['task_id'] as String? ?? '',
        studentId: json['student_id'] as String? ?? '',
        userAnswers: (json['user_answers'] as List?)?.cast<String>() ?? const [],
        attempt: (json['attempt'] as num?)?.toInt() ?? 1,
        result: json['result'] as num?,
        comment: json['comment'] as String?,
        createdAt: _parse(json['created_at']),
        updatedAt: _parse(json['updated_at']),
        task: json['task'] is Map
            ? Task.fromJson(json['task'] as Map<String, dynamic>)
            : null,
        student: json['student'] is Map
            ? User.fromJson(json['student'] as Map<String, dynamic>)
            : null,
      );

  bool get isGraded => result != null;

  static DateTime? _parse(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());
}
