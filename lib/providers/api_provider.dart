import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_client.dart';
import '../data/repositories/analytics_repository.dart';
import '../data/repositories/groups_repository.dart';
import '../data/repositories/rating_repository.dart';
import '../data/repositories/submitted_tasks_repository.dart';
import '../data/repositories/tasks_repository.dart';
import '../data/repositories/users_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final usersRepoProvider = Provider<UsersRepository>(
    (ref) => UsersRepository(ref.watch(apiClientProvider)));

final groupsRepoProvider = Provider<GroupsRepository>(
    (ref) => GroupsRepository(ref.watch(apiClientProvider)));

final tasksRepoProvider = Provider<TasksRepository>(
    (ref) => TasksRepository(ref.watch(apiClientProvider)));

final submittedTasksRepoProvider = Provider<SubmittedTasksRepository>(
    (ref) => SubmittedTasksRepository(ref.watch(apiClientProvider)));

final analyticsRepoProvider = Provider<AnalyticsRepository>(
    (ref) => AnalyticsRepository(ref.watch(apiClientProvider)));

final ratingRepoProvider = Provider<RatingRepository>(
    (ref) => RatingRepository(ref.watch(apiClientProvider)));
