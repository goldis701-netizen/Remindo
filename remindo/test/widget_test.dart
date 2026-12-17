import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindo/main.dart';

void main() {
  test(
    'AppUser falls back to a readable name instead of the raw Firebase uid',
    () {
      final user = AppUser(
        uid: 'abc123xyz',
        email: 'jane.doe@example.com',
        displayName: '',
        photoUrl: '',
      );

      expect(user.displayLabel, 'jane.doe');
    },
  );

  test('Dark theme text stays readable on the selected background', () {
    expect(AppColors.darkTextColor(Brightness.dark), Colors.white);
    expect(AppColors.darkTextColor(Brightness.light), Colors.black87);
  });
}
