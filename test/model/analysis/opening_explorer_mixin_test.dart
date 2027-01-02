import 'package:chess_srs/src/model/analysis/opening_explorer_mixin.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/node.dart';
import 'package:chess_srs/src/model/common/uci.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _State implements OpeningExplorerMixinState {
  const _State(this.variant, this.currentPath, this.currentBranchOpening);

  @override
  final Variant variant;
  @override
  final UciPath currentPath;
  @override
  final Opening? currentBranchOpening;
}

class _Notifier extends AsyncNotifier<_State> with OpeningExplorerMixin<_State> {
  _Notifier(this._root);

  final Root _root;

  @override
  Root get positionTree => _root;

  @override
  void refreshCurrentBranchOpening() {}

  @override
  Future<_State> build() async => const _State(Variant.standard, UciPath.empty, null);

  (Node, Opening?) nodeOpeningAtPublic(Node node, UciPath path, [Opening? opening]) =>
      nodeOpeningAt(node, path, opening);

  Opening? currentBranchOpeningAtPublic(UciPath path) => currentBranchOpeningAt(path);
}

final _provider = AsyncNotifierProvider<_Notifier, _State>(() {
  throw UnimplementedError('Override in tests');
});

Branch _branch(String san, Position from) {
  final move = from.parseSan(san);
  if (move == null) {
    throw ArgumentError('Invalid SAN: $san');
  }
  return Branch(sanMove: SanMove(san, move), position: from.playUnchecked(move));
}

void main() {
  group('OpeningExplorerMixin', () {
    late _Notifier notifier;
    late Root root;
    late Branch e4;
    late Branch e5;
    late Branch nf3;

    setUp(() {
      root = Root(position: Chess.initial);
      e4 = _branch('e4', root.position);
      e5 = _branch('e5', e4.position);
      nf3 = _branch('Nf3', e5.position);
      root.addChild(e4);
      e4.addChild(e5);
      e5.addChild(nf3);

      final container = ProviderContainer(
        overrides: [_provider.overrideWith(() => _Notifier(root))],
      );
      addTearDown(container.dispose);
      // Read the notifier so it can be used directly.
      container.read(_provider);
      notifier = container.read(_provider.notifier);
    });

    test('nodeOpeningAt returns root and no opening for empty path', () {
      final (node, opening) = notifier.nodeOpeningAtPublic(root, UciPath.empty);

      expect(node, same(root));
      expect(opening, isNull);
    });

    test('nodeOpeningAt returns deepest opening along path', () {
      const kingsPawn = LightOpening(eco: 'B00', name: "King's Pawn Game");
      const openGame = LightOpening(eco: 'C20', name: "King's Pawn Game");
      e4.opening = kingsPawn;
      e5.opening = openGame;

      final path = UciPath.empty + e4.id + e5.id + nf3.id;
      final (node, opening) = notifier.nodeOpeningAtPublic(root, path);

      expect(node, same(nf3));
      expect(opening, openGame);
    });

    test('nodeOpeningAt keeps ancestor opening when current node has none', () {
      const kingsPawn = LightOpening(eco: 'B00', name: "King's Pawn Game");
      e4.opening = kingsPawn;

      final path = UciPath.empty + e4.id + e5.id;
      final (node, opening) = notifier.nodeOpeningAtPublic(root, path);

      expect(node, same(e5));
      expect(opening, kingsPawn);
    });

    test('nodeOpeningAt stops at missing child and returns carried opening', () {
      const kingsPawn = LightOpening(eco: 'B00', name: "King's Pawn Game");
      e4.opening = kingsPawn;

      final missingPath = UciPath.empty + e4.id + UciCharPair.fromUci('a2a3');
      final (node, opening) = notifier.nodeOpeningAtPublic(root, missingPath);

      expect(node, same(e4));
      expect(opening, kingsPawn);
    });

    test('currentBranchOpeningAt reads opening from notifier position tree', () {
      const kingsPawn = LightOpening(eco: 'B00', name: "King's Pawn Game");
      e4.opening = kingsPawn;

      final path = UciPath.empty + e4.id + e5.id;

      expect(notifier.currentBranchOpeningAtPublic(path), kingsPawn);
      expect(notifier.currentBranchOpeningAtPublic(UciPath.empty), isNull);
    });
  });
}
