enum UserRole {
  superAdmin('super_admin'),
  admin('admin'),
  teacher('teacher'),
  superSupportTeacher('super_support_teacher'),
  supportTeacher('support_teacher'),
  student('student'),
  user('user');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String? s) {
    return UserRole.values.firstWhere(
      (r) => r.value == s,
      orElse: () => UserRole.user,
    );
  }

  static const all = UserRole.values;
}
