import 'package:flutter_test/flutter_test.dart';
import 'package:take_a_break/services/settings_sync_service.dart';

void main() {
  test('Settings sync accepts valid cloud settings', () {
    final settings = {
      'break_interval': 30,
      'daily_goal': 10,
      'notifications_enabled': 1,
      'theme_mode': 'dark',
      'updated_at': '2026-12-12T01:00:00.000Z',
    };

    final service = SettingsSyncService.instance;
    expect(service.hasValidSettings(settings), isTrue);
    expect(service.readUpdatedAt(settings)?.isUtc, isTrue);
  });

  test('Settings sync rejects a malformed cloud record', () {
    final settings = {
      'break_interval': 30,
      'daily_goal': 0,
      'notifications_enabled': 1,
      'theme_mode': 'wrong',
      'updated_at': 'invalid',
    };

    expect(SettingsSyncService.instance.hasValidSettings(settings), isFalse);
  });
}
