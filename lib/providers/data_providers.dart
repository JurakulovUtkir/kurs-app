import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analytics.dart';
import '../models/group.dart';
import '../models/rating.dart';
import '../models/submitted_task.dart';
import '../models/task.dart';
import '../models/user.dart';
import 'api_provider.dart';

// ===== Users =====
class UsersFilter {
  final String? search;
  final String? role;
  final String? groupId;
  const UsersFilter({this.search, this.role, this.groupId});

  UsersFilter copyWith({String? search, String? role, String? groupId, bool clearGroup = false, bool clearRole = false}) {
    return UsersFilter(
      search: search ?? this.search,
      role: clearRole ? null : (role ?? this.role),
      groupId: clearGroup ? null : (groupId ?? this.groupId),
    );
  }
}

final usersFilterProvider = StateProvider<UsersFilter>((ref) => const UsersFilter());

final usersListProvider = FutureProvider.autoDispose<List<User>>((ref) async {
  final filter = ref.watch(usersFilterProvider);
  final repo = ref.watch(usersRepoProvider);
  return repo.list(
    search: filter.search,
    role: filter.role,
    groupId: filter.groupId,
  );
});

final userByIdProvider =
    FutureProvider.autoDispose.family<User, String>((ref, id) async {
  return ref.watch(usersRepoProvider).getById(id);
});

// ===== Groups =====
final groupsSearchProvider = StateProvider<String>((ref) => '');

final groupsListProvider = FutureProvider.autoDispose<List<Group>>((ref) async {
  final s = ref.watch(groupsSearchProvider);
  return ref.watch(groupsRepoProvider).list(search: s);
});

// All groups (for dropdowns, no search filter)
final allGroupsProvider = FutureProvider<List<Group>>((ref) async {
  return ref.watch(groupsRepoProvider).list();
});

// ===== Tasks =====
class TasksFilter {
  final String? groupId;
  final String? title;
  const TasksFilter({this.groupId, this.title});

  TasksFilter copyWith({String? groupId, String? title, bool clearGroup = false}) {
    return TasksFilter(
      groupId: clearGroup ? null : (groupId ?? this.groupId),
      title: title ?? this.title,
    );
  }
}

final tasksFilterProvider =
    StateProvider<TasksFilter>((ref) => const TasksFilter());

final tasksListProvider = FutureProvider.autoDispose<List<Task>>((ref) async {
  final filter = ref.watch(tasksFilterProvider);
  return ref.watch(tasksRepoProvider).list(
        groupId: filter.groupId,
        title: filter.title,
      );
});

final taskByIdProvider =
    FutureProvider.autoDispose.family<Task, String>((ref, id) async {
  return ref.watch(tasksRepoProvider).getById(id);
});

// ===== Submitted tasks =====
class SubmittedFilter {
  final String? taskId;
  final String? studentId;
  const SubmittedFilter({this.taskId, this.studentId});

  SubmittedFilter copyWith({String? taskId, String? studentId, bool clearTask = false, bool clearStudent = false}) {
    return SubmittedFilter(
      taskId: clearTask ? null : (taskId ?? this.taskId),
      studentId: clearStudent ? null : (studentId ?? this.studentId),
    );
  }
}

final submittedFilterProvider =
    StateProvider<SubmittedFilter>((ref) => const SubmittedFilter());

final submittedListProvider =
    FutureProvider.autoDispose<List<SubmittedTask>>((ref) async {
  final filter = ref.watch(submittedFilterProvider);
  return ref.watch(submittedTasksRepoProvider).list(
        taskId: filter.taskId,
        studentId: filter.studentId,
      );
});

// ===== Analytics =====
final analyticsGroupProvider = StateProvider<String?>((ref) => null);

final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) async {
  final groupId = ref.watch(analyticsGroupProvider);
  return ref.watch(analyticsRepoProvider).getStats(groupId: groupId);
});

// ===== Rating =====
class RatingFilter {
  final String period;
  final String? taskId;
  final String? groupId;
  const RatingFilter({this.period = 'all', this.taskId, this.groupId});

  RatingFilter copyWith({String? period, String? taskId, String? groupId, bool clearTask = false, bool clearGroup = false}) {
    return RatingFilter(
      period: period ?? this.period,
      taskId: clearTask ? null : (taskId ?? this.taskId),
      groupId: clearGroup ? null : (groupId ?? this.groupId),
    );
  }
}

final ratingFilterProvider =
    StateProvider<RatingFilter>((ref) => const RatingFilter());

final ratingProvider = FutureProvider.autoDispose<RatingResponse>((ref) async {
  final filter = ref.watch(ratingFilterProvider);
  return ref.watch(ratingRepoProvider).list(
        period: filter.period,
        taskId: filter.taskId,
        groupId: filter.groupId,
      );
});

final availableRatingTasksProvider =
    FutureProvider<List<AvailableTask>>((ref) async {
  return ref.watch(ratingRepoProvider).availableTasks();
});
