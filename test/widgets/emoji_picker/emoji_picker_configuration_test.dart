import 'package:chess_srs/src/widgets/emoji_picker/emoji_picker_configuration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmojiSkinTone', () {
    test('declares stable values in expected order', () {
      expect(EmojiSkinTone.values, const [
        EmojiSkinTone.none,
        EmojiSkinTone.light,
        EmojiSkinTone.mediumLight,
        EmojiSkinTone.medium,
        EmojiSkinTone.mediumDark,
        EmojiSkinTone.dark,
      ]);
    });
  });

  group('EmojiPickerConfiguration', () {
    test('uses expected defaults', () {
      const config = EmojiPickerConfiguration();

      expect(config.perLine, 9);
      expect(config.emojiSize, 24);
      expect(config.showTabs, isTrue);
      expect(config.showRecentTab, isTrue);
      expect(config.showSearchBar, isTrue);
      expect(config.showSectionHeader, isTrue);
      expect(config.defaultSkinTone, EmojiSkinTone.none);
    });

    test('stores provided custom values', () {
      const config = EmojiPickerConfiguration(
        perLine: 7,
        emojiSize: 32,
        showTabs: false,
        showRecentTab: false,
        showSearchBar: false,
        showSectionHeader: false,
        defaultSkinTone: EmojiSkinTone.mediumDark,
      );

      expect(config.perLine, 7);
      expect(config.emojiSize, 32);
      expect(config.showTabs, isFalse);
      expect(config.showRecentTab, isFalse);
      expect(config.showSearchBar, isFalse);
      expect(config.showSectionHeader, isFalse);
      expect(config.defaultSkinTone, EmojiSkinTone.mediumDark);
    });
  });
}
