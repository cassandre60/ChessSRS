// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

// lib/src/db/database.dart owns the app database lifecycle: the declared
// schema version, the retention TTLs, and the late-column top-up. This
// file is the companion unit-test set for that target (backlog item
// TEST-004); the downgrade-refusal archive policy has its own suite in
// test/db/downgrade_archive_test.dart.

import 'dart:io';

import 'package:chess_srs/src/db/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory tempDir;
  late String dbPath;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('chess_srs_db_test_');
    dbPath = p.join(tempDir.path, 'database.db');
    addTearDown(() {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });
  });

  group('database constants', () {
    test('database name, retention windows, and anon storage id are pinned', () {
      expect(kLichessDatabaseName, 'chess_srs.db');
      expect(kStorageAnonId, '**anonymous**');
      expect(puzzleTTL, const Duration(days: 60));
      expect(corresGameTTL, const Duration(days: 60));
      expect(gameTTL, const Duration(days: 90));
      expect(chatReadMessagesTTL, const Duration(days: 180));
      expect(httpLogTTL, const Duration(days: 7));
      expect(appLogTTL, const Duration(days: 7));
    });
  });

  group('openAppDatabase schema', () {
    test('a fresh open stamps schema version 23 and creates the app tables', () async {
      final db = await openAppDatabase(databaseFactoryFfi, dbPath);
      addTearDown(db.close);

      final versionRow = await db.rawQuery('PRAGMA user_version');
      expect(versionRow.single['user_version'], 23);

      final tableRows = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      final tables = tableRows.map((row) => row['name']!).toSet();
      expect(
        tables,
        containsAll(const <String>[
          'puzzle',
          'puzzle_batchs',
          'correspondence_game',
          'chat_read_messages',
          'game',
          'http_log',
          'app_log',
          'srs_study',
          'srs_study_remote',
          'srs_chapter',
          'srs_decision',
          'position_knowledge_state',
          'srs_review_state',
          'srs_review_event',
          'srs_unlocked_decision',
          'srs_node',
        ]),
      );
    });

    test('the fresh schema carries the late SRS column', () async {
      final db = await openAppDatabase(databaseFactoryFfi, dbPath);
      addTearDown(db.close);

      final columns = await db.rawQuery('PRAGMA table_info(position_knowledge_state)');
      expect(columns.any((column) => column['name'] == 'lastExposedAt'), isTrue);
    });

    test('a database predating lastExposedAt gets the column top-up on open', () async {
      final db = await openAppDatabase(databaseFactoryFfi, dbPath);
      await db.execute('ALTER TABLE position_knowledge_state DROP COLUMN lastExposedAt');
      await db.close();

      final reopened = await openAppDatabase(databaseFactoryFfi, dbPath);
      addTearDown(reopened.close);

      final columns = await reopened.rawQuery('PRAGMA table_info(position_knowledge_state)');
      expect(columns.any((column) => column['name'] == 'lastExposedAt'), isTrue);
    });
  });

  group('retention ttl', () {
    test('expired http_log rows are swept on reopen, recent rows survive', () async {
      final db = await openAppDatabase(databaseFactoryFfi, dbPath);
      final stale = DateTime.now().subtract(const Duration(days: 9));
      final fresh = DateTime.now();
      await db.insert('http_log', {
        'httpLogId': 'log-old',
        'requestDateTime': stale.toIso8601String(),
        'requestMethod': 'GET',
        'requestUrl': 'https://example.com/old',
        'lastModified': stale.toIso8601String(),
      });
      await db.insert('http_log', {
        'httpLogId': 'log-new',
        'requestDateTime': fresh.toIso8601String(),
        'requestMethod': 'GET',
        'requestUrl': 'https://example.com/new',
        'lastModified': fresh.toIso8601String(),
      });
      await db.close();

      final reopened = await openAppDatabase(databaseFactoryFfi, dbPath);
      addTearDown(reopened.close);

      final rows = await reopened.query('http_log', orderBy: 'httpLogId');
      expect(rows.map((row) => row['httpLogId']!), ['log-new']);
    });
  });
}
