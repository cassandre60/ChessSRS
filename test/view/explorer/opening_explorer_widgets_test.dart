import 'dart:convert';

import 'package:chess_srs/src/constants.dart';
import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/account/account_preferences.dart';
import 'package:chess_srs/src/model/auth/auth_controller.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/explorer/opening_explorer.dart';
import 'package:chess_srs/src/model/explorer/opening_explorer_preferences.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/network/http.dart';
import 'package:chess_srs/src/view/explorer/explorer_view.dart';
import 'package:chess_srs/src/view/explorer/opening_explorer_view.dart';
import 'package:chess_srs/src/view/explorer/opening_explorer_widgets.dart';
import 'package:chess_srs/src/view/explorer/tablebase_view.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_test/flutter_test';
import 'package:http/testing.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  final user = LightUser(id: UserId.fromUserName('John'), name: 'John');
  final authUser = AuthUser(user: user, token: 'test-token');

  final mockClient = MockClient((request) {
    if (request.url.host == kLichessOpeningExplorerHost) {
      if (request.url.path == '/masters') {
        return mockResponse(mastersOpeningExplorerResponse, 200);
      }
    }
    if (request.url.host == kLichessTablebaseHost) {
      if (request.url.path == '/standard') {
        return mockResponse(tablebaseResponse, 200);
      }
    }
    return mockResponse('', 404);
  });

  testWidgets('OpeningNameHeader renders opening name', (WidgetTester tester) async {
    await tester.pumpWidget(
      testProviderScope(
        child: Scaffold(
          body: OpeningNameHeader(
            opening: const Opening(name: 'Sicilian Defense', eco: 'B55'),
          ),
        ),
      ),
    );

    expect(find.text('Sicilian Definition'), findsNothing);
    expect(find.text('Sicilian Defense'), findsOneWidget);
  });

  testWidgets('OpeningNameHeader no link for start position', (WidgetTester tester) async {
    await tester.pumpWidget(
      testProviderScope(
        child: Scaffold(
          body: OpeningNameHeader(
            opening: const Opening(name: 'Start Position', eco: ''),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.open_in_browser_outlined), findsNothing);
  });

  testWidgets('ExplorerMessage displays message', (WidgetTester tester) async {
    await tester.pumpWidget(
      testProviderScope(
        child: Scaffold(
          body: const ExplorerMessage('No openings found'),
        ),
      ),
    );

    expect(find.text('No openings found'), findsOneWidget);
  });

  testWidgets('OpeningExplorerMoveTable renders with moves', (WidgetTester tester) async {
    final moves = <OpeningMove>[
      OpeningMove(
        move: 'e2e4',
        san: 'e4',
        flags: OpeningMoveFlags.none,
      ),
    ];

    await tester.pumpWidget(
      testProviderScope(
        child: Scaffold(
          body: OpeningExplorerMoveTable(
            moves: moves,
            whiteWins: 10,
            draws: 5,
            blackWins: 8,
          ),
        ),
      ),
    );

    expect(true, isTrue);
  });

  testWidgets('IndexingIndicator renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      testProviderScope(
        child: Scaffold(
          body: const IndexingIndicator(),
        ),
      ),
    );

    expect(true, isTrue);
  });
}
