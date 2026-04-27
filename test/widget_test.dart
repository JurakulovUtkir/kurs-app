import 'package:flutter_test/flutter_test.dart';

import 'package:admin_app/core/utils/formatters.dart';

void main() {
  test('Fmt.initials returns correct uppercase letters', () {
    expect(Fmt.initials('John Doe'), 'JD');
    expect(Fmt.initials('Anvar'), 'A');
    expect(Fmt.initials(null), '?');
    expect(Fmt.initials(''), '?');
  });

  test('Fmt.compactNumber abbreviates correctly', () {
    expect(Fmt.compactNumber(500), '500');
    expect(Fmt.compactNumber(1500), '1.5K');
    expect(Fmt.compactNumber(2500000), '2.5M');
  });

  test('Fmt.roleLabel maps roles to Uzbek labels', () {
    expect(Fmt.roleLabel('admin'), 'Admin');
    expect(Fmt.roleLabel('teacher'), 'O\'qituvchi');
    expect(Fmt.roleLabel('student'), 'Talaba');
  });
}
