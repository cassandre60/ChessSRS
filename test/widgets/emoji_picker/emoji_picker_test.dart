import 'package:chess_srs/src/network/http.dart';
import 'package:chess_srs/src/widgets/emoji_picker/emoji_item.dart';
import 'package:chess_srs/src/widgets/emoji_picker/emoji_picker.dart';
import 'package:chess_srs/src/widgets/emoji_picker/emoji_picker_configuration.dart';
import 'package:chess_srs/src/widgets/emoji_picker/emoji_picker_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

final _offlineImageClient = MockClient((_) async => http.Response('', 404));

// Two categories with one emoji each, so every section fits the test surface
// without scrolling. The emoji "src" is only ever handed to the item builder or
// the onEmojiSelected callback; the default item renders it as a network image
// that fails against [_offlineImageClient] and falls back to an empty widget.
const _emojiData = EmojiData(
  categories: [
    Category(id: 'smileys', name: 'Smileys', emojiIds: ['smileys.grinning']),
    Category(id: 'activity', name: 'Activity', emojiIds: ['activity.soccer-ball']),
  ],
  emojis: {
    'smileys.grinning': Emoji(
      id: 'smileys.grinning',
      name: 'grinning',
      keywords: {'smileys', 'grinning'},
      skins: [Skin(src: 'https://example.com/grinning.png')],
    ),
    'activity.soccer-ball': Emoji(
      id: 'activity.soccer-ball',
      name: 'soccer-ball',
      keywords: {'activity', 'soccer'},
      skins: [Skin(src: 'https://example.com/soccer-ball.png')],
    ),
  },
);

Future<Widget> _picker(
  WidgetTester tester, {
  EmojiPickerConfiguration configuration = const EmojiPickerConfiguration(),
  EmojiSectionHeaderBuilder? headerBuilder,
  EmojiItemBuilder? itemBuilder,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    overrides: {
      defaultClientProvider: defaultClientProvider.overrideWith(
        (ref) => DefaultClient(_offlineImageClient, userAgent: 'test'),
      ),
    },
    home: EmojiPicker(
      emojiData: _emojiData,
      onEmojiSelected: (_, _) {},
      configuration: configuration,
      headerBuilder: headerBuilder,
      itemBuilder: itemBuilder,
    ),
  );
  return app;
}

/// Unmounts the picker and fires the section-visibility debounce (250 ms).
///
/// Unmounting makes every SliverVisibilityDetector emit a final hide event,
/// which re-arms the debounce timer from the widget's post-frame callback —
/// including during the framework's own post-test cleanup, which would leave
/// the timer pending and fail the test. Doing it here first lets the timer be
/// elapsed inside the test body (its action early-returns once no section is
/// visible, so nothing touches the disposed tab controller).
Future<void> _flushDebounce(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  group('EmojiPicker', () {
    testWidgets('renders tab bar, search bar, section headers and default items', (tester) async {
      await tester.pumpWidget(await _picker(tester));
      await tester.pump();

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      // The search field carries the localized search hint.
      expect(tester.widget<TextField>(find.byType(TextField)).decoration?.hintText, isNotEmpty);

      // Section headers name their category.
      expect(find.text('Smileys'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);

      // The default item builder renders one EmojiItem per emoji.
      expect(find.byType(EmojiItem), findsNWidgets(2));

      // Tab icons map from the category id.
      expect(find.byIcon(Icons.emoji_emotions_outlined), findsOneWidget);
      expect(find.byIcon(Icons.sports_basketball_outlined), findsOneWidget);

      await _flushDebounce(tester);
    });

    testWidgets('tapping the default item reports the emoji id and source', (tester) async {
      final selected = <(String, String)>[];

      final app = await makeTestProviderScopeApp(
        tester,
        overrides: {
          defaultClientProvider: defaultClientProvider.overrideWith(
            (ref) => DefaultClient(_offlineImageClient, userAgent: 'test'),
          ),
        },
        home: EmojiPicker(
          emojiData: _emojiData,
          onEmojiSelected: (emojiId, emoji) => selected.add((emojiId, emoji)),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pump();

      await tester.tap(find.byType(EmojiItem).first);
      await tester.pump();

      expect(selected, [('smileys.grinning', 'https://example.com/grinning.png')]);

      await _flushDebounce(tester);
    });

    testWidgets('search filters sections and shows the empty-state message', (tester) async {
      await tester.pumpWidget(await _picker(tester));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'soccer');
      await tester.pump();

      expect(find.text('Smileys'), findsNothing);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.byType(EmojiItem), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'no-such-keyword');
      await tester.pump();

      expect(find.text('Oops, no emoji found'), findsOneWidget);
      expect(find.byType(EmojiItem), findsNothing);

      await _flushDebounce(tester);
    });

    testWidgets('the search bar clear button restores the full list', (tester) async {
      await tester.pumpWidget(await _picker(tester));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'soccer');
      await tester.pump();
      expect(find.text('Smileys'), findsNothing);

      // The clear button is labelled with the localized clear tooltip.
      expect(
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.clear)).tooltip,
        isNotEmpty,
      );
      await tester.tap(find.widgetWithIcon(IconButton, Icons.clear));
      await tester.pump();

      expect(find.text('Smileys'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);

      await _flushDebounce(tester);
    });

    testWidgets('custom header and item builders replace the defaults', (tester) async {
      await tester.pumpWidget(
        await _picker(
          tester,
          headerBuilder: (context, category) => Text('HEADER:${category.id}'),
          itemBuilder: (context, emojiId, emoji, callback) => Text('ITEM:$emojiId'),
        ),
      );
      await tester.pump();

      expect(find.text('HEADER:smileys'), findsOneWidget);
      expect(find.text('HEADER:activity'), findsOneWidget);
      expect(find.text('ITEM:smileys.grinning'), findsOneWidget);
      expect(find.text('ITEM:activity.soccer-ball'), findsOneWidget);
      expect(find.byType(EmojiItem), findsNothing);
      expect(find.byType(EmojiSectionHeader), findsNothing);

      await _flushDebounce(tester);
    });

    testWidgets('configuration can hide the tab bar and search bar', (tester) async {
      await tester.pumpWidget(
        await _picker(
          tester,
          configuration: const EmojiPickerConfiguration(showTabs: false, showSearchBar: false),
        ),
      );
      await tester.pump();

      expect(find.byType(TabBar), findsNothing);
      expect(find.byType(TextField), findsNothing);

      // Sections still render without the search-driven filtering path.
      expect(find.text('Smileys'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);

      await _flushDebounce(tester);
    });
  });
}
