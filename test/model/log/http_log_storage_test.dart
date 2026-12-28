import 'package:chess_srs/src/model/log/http_log_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late HttpLogStorage storage;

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
      CREATE TABLE http_log(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        httpLogId TEXT NOT NULL UNIQUE,
        requestDateTime TEXT NOT NULL,
        requestMethod TEXT NOT NULL,
        requestUrl TEXT NOT NULL,
        responseCode INTEGER,
        responseDateTime TEXT,
        lastModified TEXT NOT NULL,
        errorMessage TEXT
      )
    ''');
    storage = HttpLogStorage(db);
  });

  HttpLogEntry entry(
    String id, {
    String method = 'GET',
    String url = 'https://lichess.org/api/account',
    DateTime? at,
    int? responseCode,
    DateTime? responseDateTime,
    String? errorMessage,
  }) {
    return HttpLogEntry(
      httpLogId: id,
      requestMethod: method,
      requestUrl: Uri.parse(url),
      requestDateTime: at ?? DateTime.utc(2026, 1, 1, 12, 0, 0),
      responseCode: responseCode,
      responseDateTime: responseDateTime,
      errorMessage: errorMessage,
    );
  }

  group('HttpLogStorage', () {
    test('page returns newest first and paginates with cursor', () async {
      await storage.save(entry('1', at: DateTime.utc(2026, 1, 1, 10)));
      await storage.save(entry('2', at: DateTime.utc(2026, 1, 1, 11)));
      await storage.save(entry('3', at: DateTime.utc(2026, 1, 1, 12)));

      final firstPage = await storage.page(limit: 2);
      expect(firstPage.items.map((e) => e.httpLogId).toList(), ['3', '2']);
      expect(firstPage.next, isNotNull);

      final secondPage = await storage.page(cursor: firstPage.next, limit: 2);
      expect(secondPage.items.map((e) => e.httpLogId).toList(), ['1']);
      expect(secondPage.next, isNull);
    });

    test('page filters by method, url, or error message', () async {
      await storage.save(entry('a', method: 'GET', url: 'https://lichess.org/api/account'));
      await storage.save(
        entry('b', method: 'POST', url: 'https://lichess.org/api/puzzle'),
      );
      await storage.save(
        entry(
          'c',
          method: 'GET',
          url: 'https://lichess.org/api/other',
          errorMessage: 'timeout while connecting',
        ),
      );

      final byMethod = await storage.page(searchQuery: 'post');
      expect(byMethod.items.map((e) => e.httpLogId).toList(), ['b']);

      final byUrl = await storage.page(searchQuery: 'puzzle');
      expect(byUrl.items.map((e) => e.httpLogId).toList(), ['b']);

      final byError = await storage.page(searchQuery: 'timeout');
      expect(byError.items.map((e) => e.httpLogId).toList(), ['c']);
    });

    test('updateWithResponse stores response fields', () async {
      await storage.save(entry('r1'));

      final responseAt = DateTime.utc(2026, 1, 1, 12, 0, 1);
      await storage.updateWithResponse('r1', responseCode: 200, responseDateTime: responseAt);

      final page = await storage.page();
      expect(page.items, hasLength(1));
      final saved = page.items.single;
      expect(saved.responseCode, 200);
      expect(saved.responseDateTime, responseAt);
      expect(saved.hasResponse, isTrue);
      expect(saved.elapsed, const Duration(seconds: 1));
    });

    test('deleteAll removes stored entries', () async {
      await storage.save(entry('d1'));
      await storage.save(entry('d2'));

      await storage.deleteAll();

      final page = await storage.page();
      expect(page.items, isEmpty);
      expect(page.next, isNull);
    });
  });

  group('HttpLogEntry', () {
    test('hasResponse is false for missing or zero response code', () {
      expect(entry('x').hasResponse, isFalse);
      expect(entry('y', responseCode: 0).hasResponse, isFalse);
      expect(entry('z', responseCode: 404).hasResponse, isTrue);
    });

    test('json round trip preserves fields', () {
      final original = entry(
        'json-1',
        method: 'POST',
        url: 'https://lichess.org/api/study',
        at: DateTime.utc(2026, 6, 1, 8, 30),
        responseCode: 201,
        responseDateTime: DateTime.utc(2026, 6, 1, 8, 31),
        errorMessage: null,
      );

      final decoded = HttpLogEntry.fromJson(original.toJson());
      expect(decoded, original);
    });
  });
}
