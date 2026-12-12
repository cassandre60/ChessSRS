import 'package:chess_srs/src/model/log/app_log_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

import '../../test_container.dart';

void main() {
  test('AppLogService captures redacted records and clears them', () async {
    final container = await makeContainer();
    addTearDown(container.dispose);
    final service = container.read(appLogServiceProvider);

    expect(service.logs, isEmpty);

    service.start();

    final logger = Logger('TestAppLogService');
    logger.info('plain message');
    logger.warning('Bearer secret-token-123 leaked');

    final logs = service.logs.toList();
    expect(logs, hasLength(2));
    expect(logs[0].message, 'plain message');
    expect(logs[0].loggerName, 'TestAppLogService');
    expect(logs[1].message, contains('Bearer ***'));
    expect(logs[1].message, isNot(contains('secret-token-123')));
    expect(logs[1].level, Level.WARNING);

    service.clear();

    expect(service.logs, isEmpty);
  });
}
