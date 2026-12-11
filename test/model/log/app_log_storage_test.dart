// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/model/log/app_log_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AppLogStorage storage;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);

    await db.execute('''
      CREATE TABLE app_log(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        logTime TEXT NOT NULL,
        loggerName TEXT NOT NULL,
        levelValue INTEGER NOT NULL,
        levelName TEXT NOT NULL,
        message TEXT NOT NULL,
        error TEXT,
        stackTrace TEXT,
        lastModified TEXT NOT NULL
      )
    ''');
    storage = AppLogStorage(db);
  });

  AppLogEntry entry({
    required String message,
    String loggerName = 'TestLogger',
    int levelValue = 800,
    String levelName = 'INFO',
    String? error,
    String? stackTrace,
    DateTime? logTime,
  }) => AppLogEntry(
    logTime: logTime ?? DateTime.utc(2026, 1, 1),
    loggerName: loggerName,
    levelValue: levelValue,
    levelName: levelName,
    message: message,
    error: error,
    stackTrace: stackTrace,
  );

  test('page returns saved entries newest-first and maps fields', () async {
    final older = entry(
      message: 'older',
      loggerName: 'A.Logger',
      levelValue: 700,
      levelName: 'CONFIG',
      error: 'err',
      stackTrace: 'st',
      logTime: DateTime.utc(2026, 1, 1, 10),
    );
    final newer = entry(
      message: 'newer',
      loggerName: 'B.Logger',
      levelValue: 900,
      levelName: 'WARNING',
      logTime: DateTime.utc(2026, 1, 1, 11),
    );

    await storage.save(older);
    await storage.save(newer);

    final page = await storage.page();

    expect(page.next, isNull);
    expect(page.items.map((e) => e.message), ['newer', 'older']);
    expect(page.items.first.loggerName, 'B.Logger');
    expect(page.items.first.levelValue, 900);
    expect(page.items.first.levelName, 'WARNING');
    expect(page.items.first.logTime, DateTime.utc(2026, 1, 1, 11));
    expect(page.items.last.error, 'err');
    expect(page.items.last.stackTrace, 'st');
  });

  test('page paginates by cursor and reports next page id', () async {
    for (final msg in ['1', '2', '3']) {
      await storage.save(entry(message: msg));
    }

    final first = await storage.page(limit: 2);
    expect(first.items.map((e) => e.message), ['3', '2']);
    expect(first.next, isNotNull);

    final second = await storage.page(limit: 2, cursor: first.next);
    expect(second.items.map((e) => e.message), ['1']);
    expect(second.next, isNull);
  });

  test('page filters by minLevelValue', () async {
    await storage.save(entry(message: 'info', levelValue: 800, levelName: 'INFO'));
    await storage.save(entry(message: 'warn', levelValue: 900, levelName: 'WARNING'));
    await storage.save(entry(message: 'severe', levelValue: 1000, levelName: 'SEVERE'));

    final page = await storage.page(minLevelValue: 900);

    expect(page.items.map((e) => e.message), unorderedEquals(['warn', 'severe']));
    expect(page.items.every((e) => e.levelValue >= 900), isTrue);
  });

  test('page filters by searchQuery across message, loggerName, and error', () async {
    await storage.save(entry(message: 'hello world', loggerName: 'Alpha'));
    await storage.save(entry(message: 'nothing', loggerName: 'MatchLogger'));
    await storage.save(entry(message: 'nothing', loggerName: 'Beta', error: 'MatchError'));

    final byMessage = await storage.page(searchQuery: 'hello');
    expect(byMessage.items.map((e) => e.message), ['hello world']);

    final byLogger = await storage.page(searchQuery: 'MatchLogger');
    expect(byLogger.items.map((e) => e.loggerName), ['MatchLogger']);

    final byError = await storage.page(searchQuery: 'MatchError');
    expect(byError.items.map((e) => e.error), ['MatchError']);
  });

  test('page filters by loggerNamePrefixes as prefix match only', () async {
    await storage.save(entry(message: 'engine-root', loggerName: 'Engine'));
    await storage.save(entry(message: 'engine-child', loggerName: 'Engine.Stockfish'));
    await storage.save(entry(message: 'review', loggerName: 'ReviewEngine'));
    await storage.save(entry(message: 'other', loggerName: 'Network'));

    final page = await storage.page(loggerNamePrefixes: const ['Engine']);

    expect(
      page.items.map((e) => e.message),
      unorderedEquals(['engine-root', 'engine-child']),
      reason: 'prefix match must not include ReviewEngine',
    );
  });

  test('deleteAll removes every stored entry', () async {
    await storage.save(entry(message: 'a'));
    await storage.save(entry(message: 'b'));

    await storage.deleteAll();

    final page = await storage.page();
    expect(page.items, isEmpty);
    expect(page.next, isNull);
  });
}
