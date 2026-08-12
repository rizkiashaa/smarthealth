import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dashboard assets are declared in pubspec', () {
    final pubspecFile = File('pubspec.yaml');
    final pubspecContent = pubspecFile.readAsStringSync();

    const requiredAssets = <String>[
      'assets/menu_doctor.png',
      'assets/menu_schedule.png',
      'assets/menu_map.png',
      'assets/menu_history.png',
      'assets/menu_profile.png',
      'assets/menu_settings.png',
    ];

    for (final asset in requiredAssets) {
      expect(pubspecContent, contains('    - $asset'));
    }
  });
}
