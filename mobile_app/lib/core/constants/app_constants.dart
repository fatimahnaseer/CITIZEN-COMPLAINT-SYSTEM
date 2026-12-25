import 'package:flutter/material.dart';

/// Shared constants, API base URL, and the 9 civic issue categories.
class ApiConstants {
  // Use 10.0.2.2 for Android emulator; change to 127.0.0.1 for iOS/Desktop/Web.
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static const String demoOtpCode = '123456';
}

class IssueCategoryOption {
  final String key;
  final String label;
  final String urduLabel;
  final IconData icon;
  final bool isRestrictedSafety;

  const IssueCategoryOption({
    required this.key,
    required this.label,
    required this.urduLabel,
    required this.icon,
    this.isRestrictedSafety = false,
  });
}

class AppCategories {
  static const List<IssueCategoryOption> all = [
    IssueCategoryOption(key: 'pothole', label: 'Road / pothole', urduLabel: 'سڑک / گڑھا', icon: Icons.add_road),
    IssueCategoryOption(key: 'garbage', label: 'Garbage', urduLabel: 'کوڑا کرکٹ', icon: Icons.delete_outline),
    IssueCategoryOption(key: 'sewage', label: 'Sewage overflow', urduLabel: 'سیوریج', icon: Icons.water_damage_outlined),
    IssueCategoryOption(key: 'water', label: 'Water leakage', urduLabel: 'پانی کا رساؤ', icon: Icons.water_drop_outlined),
    IssueCategoryOption(key: 'streetlight', label: 'Streetlight', urduLabel: 'اسٹریٹ لائٹ', icon: Icons.lightbulb_outline),
    IssueCategoryOption(key: 'electricity', label: 'Electricity', urduLabel: 'بجلی', icon: Icons.electric_bolt_outlined),
    IssueCategoryOption(key: 'gas', label: 'Gas supply', urduLabel: 'گیس فراہمی', icon: Icons.local_fire_department_outlined),
    IssueCategoryOption(
      key: 'womens_safety',
      label: 'Women safety',
      urduLabel: 'خواتین کا تحفظ',
      icon: Icons.shield_outlined,
      isRestrictedSafety: true,
    ),
    IssueCategoryOption(key: 'parking', label: 'Parking', urduLabel: 'پارکنگ', icon: Icons.local_parking_outlined),
  ];

  static String labelFor(String key) {
    for (final item in all) {
      if (item.key == key) return item.label;
    }
    return key;
  }
}
