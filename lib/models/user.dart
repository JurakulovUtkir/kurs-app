import 'group.dart';

class User {
  final String id;
  final String? fullName;
  final String? chatId;
  final String? username;
  final String role;
  final String? status;
  final String? groupId;
  final DateTime? subscription;
  final int currentStreak;
  final int longestStreak;
  final DateTime? streakStartedAt;
  final int shields;
  final int totalBalls;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Group? group;

  User({
    required this.id,
    this.fullName,
    this.chatId,
    this.username,
    required this.role,
    this.status,
    this.groupId,
    this.subscription,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.streakStartedAt,
    this.shields = 0,
    this.totalBalls = 0,
    this.createdAt,
    this.updatedAt,
    this.group,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        fullName: json['full_name'] as String?,
        chatId: json['chat_id']?.toString(),
        username: json['username'] as String?,
        role: json['role'] as String? ?? 'user',
        status: json['status'] as String?,
        groupId: json['group_id'] as String?,
        subscription: _parse(json['subscription']),
        currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
        longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
        streakStartedAt: _parse(json['streak_started_at']),
        shields: (json['shields'] as num?)?.toInt() ?? 0,
        totalBalls: (json['total_balls'] as num?)?.toInt() ?? 0,
        createdAt: _parse(json['created_at']),
        updatedAt: _parse(json['updated_at']),
        group: json['group'] is Map
            ? Group.fromJson(json['group'] as Map<String, dynamic>)
            : null,
      );

  bool get isSubscriptionActive {
    if (subscription == null) return false;
    return subscription!.isAfter(DateTime.now());
  }

  static DateTime? _parse(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());
}
