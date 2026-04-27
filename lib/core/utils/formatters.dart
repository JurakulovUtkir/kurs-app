import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static String date(DateTime? d) {
    if (d == null) return '—';
    return DateFormat('dd MMM yyyy').format(d.toLocal());
  }

  static String dateTime(DateTime? d) {
    if (d == null) return '—';
    return DateFormat('dd MMM yyyy, HH:mm').format(d.toLocal());
  }

  static String relative(DateTime? d) {
    if (d == null) return '—';
    final now = DateTime.now();
    final diff = d.difference(now);
    final abs = diff.abs();
    final isFuture = !diff.isNegative;
    String unit;
    int value;
    if (abs.inDays >= 1) {
      value = abs.inDays;
      unit = 'kun';
    } else if (abs.inHours >= 1) {
      value = abs.inHours;
      unit = 'soat';
    } else if (abs.inMinutes >= 1) {
      value = abs.inMinutes;
      unit = 'daqiqa';
    } else {
      return 'hozir';
    }
    return isFuture ? '$value $unit qoldi' : '$value $unit oldin';
  }

  static String roleLabel(String role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      case 'teacher':
        return 'O\'qituvchi';
      case 'super_support_teacher':
        return 'Bosh Support';
      case 'support_teacher':
        return 'Support';
      case 'student':
        return 'Talaba';
      case 'user':
        return 'Foydalanuvchi';
      default:
        return role;
    }
  }

  static String statusLabel(String? status) {
    switch (status) {
      case 'member':
        return 'Faol';
      case 'kicked':
        return 'Chiqarilgan';
      case 'left':
        return 'Tark etgan';
      default:
        return status ?? '—';
    }
  }

  static String compactNumber(num n) {
    if (n.abs() >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    }
    if (n.abs() >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return n.toString();
  }

  static String initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    String firstGrapheme(String s) {
      if (s.isEmpty) return '';
      // Use runes to safely handle surrogate pairs and most emoji.
      final r = s.runes.first;
      return String.fromCharCode(r);
    }

    if (parts.length == 1) return firstGrapheme(parts.first).toUpperCase();
    return (firstGrapheme(parts[0]) + firstGrapheme(parts[1])).toUpperCase();
  }
}
