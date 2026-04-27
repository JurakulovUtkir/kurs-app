class RatingEntry {
  final int rank;
  final String userId;
  final String? fullName;
  final String? username;
  final String? groupId;
  final String? groupName;
  final num totalBalls;
  final int submissions;
  final bool isCurrentUser;

  RatingEntry({
    required this.rank,
    required this.userId,
    this.fullName,
    this.username,
    this.groupId,
    this.groupName,
    required this.totalBalls,
    required this.submissions,
    required this.isCurrentUser,
  });

  factory RatingEntry.fromJson(Map<String, dynamic> json) => RatingEntry(
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        userId: json['user_id'] as String? ?? '',
        fullName: json['full_name'] as String?,
        username: json['username'] as String?,
        groupId: json['group_id'] as String?,
        groupName: json['group_name'] as String?,
        totalBalls: (json['total_balls'] as num?) ?? 0,
        submissions: (json['submissions'] as num?)?.toInt() ?? 0,
        isCurrentUser: json['is_current_user'] as bool? ?? false,
      );
}

class RatingResponse {
  final String period;
  final String? taskId;
  final String? taskTitle;
  final List<RatingEntry> top3;
  final List<RatingEntry> entries;
  final int totalStudents;

  RatingResponse({
    required this.period,
    this.taskId,
    this.taskTitle,
    required this.top3,
    required this.entries,
    required this.totalStudents,
  });

  factory RatingResponse.fromJson(Map<String, dynamic> json) => RatingResponse(
        period: json['period'] as String? ?? 'all',
        taskId: json['task_id'] as String?,
        taskTitle: json['task_title'] as String?,
        top3: ((json['top3'] as List?) ?? [])
            .map((e) => RatingEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        entries: ((json['entries'] as List?) ?? [])
            .map((e) => RatingEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      );
}

class AvailableTask {
  final String id;
  final String title;
  final String? groupName;

  AvailableTask({required this.id, required this.title, this.groupName});

  factory AvailableTask.fromJson(Map<String, dynamic> json) => AvailableTask(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        groupName: json['group_name'] as String?,
      );
}
