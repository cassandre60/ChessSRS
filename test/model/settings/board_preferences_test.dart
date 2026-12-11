// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:ui' show Color;

import 'package:chess_srs/src/model/settings/board_preferences.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:chessground/chessground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';

void main() {
  group('BoardPrefs.defaults', () {
    test('has expected default values', () {
      const prefs = BoardPrefs.defaults;

      expect(prefs.pieceSet, PieceSet.cburnett);
      expect(prefs.boardTheme, BoardTheme.diagram);
      expect(prefs.immersiveModeWhilePlaying, isFalse);
      expect(prefs.hapticFeedback, isTrue);
      expect(prefs.showLegalMoves, isTrue);
      expect(prefs.boardHighlights, isTrue);
      expect(prefs.coordinates, isTrue);
      expect(prefs.pieceAnimation, isTrue);
      expect(prefs.materialDifferenceFormat, MaterialDifferenceFormat.materialDifference);
      expect(prefs.clockPosition, ClockPosition.right);
      expect(prefs.landscapeBoardPosition, LandscapeBoardPosition.left);
      expect(prefs.pieceShiftMethod, PieceShiftMethod.either);
      expect(prefs.moveOnRelease, isFalse);
      expect(prefs.castlingMethod, CastlingMethod.kingOverRook);
      expect(prefs.moveListDisplay, isTrue);
      expect(prefs.premoves, isTrue);
      expect(prefs.confirmResignAndDraw, isTrue);
      expect(prefs.enableShapeDrawings, isTrue);
      expect(prefs.magnifyDraggedPiece, isTrue);
      expect(prefs.dragTargetKind, DragTargetKind.circle);
      expect(prefs.shapeColor, ShapeColor.green);
      expect(prefs.showBorder, isFalse);
      expect(prefs.brightness, kBoardDefaultBrightnessFilter);
      expect(prefs.hue, kBoardDefaultHueFilter);
    });
  });

  group('BoardPrefs JSON', () {
    test('toJson/fromJson round-trips explicit values', () {
      const prefs = BoardPrefs(
        pieceSet: PieceSet.merida,
        boardTheme: BoardTheme.wood,
        immersiveModeWhilePlaying: true,
        hapticFeedback: false,
        showLegalMoves: false,
        boardHighlights: false,
        coordinates: false,
        pieceAnimation: false,
        materialDifferenceFormat: MaterialDifferenceFormat.capturedPieces,
        clockPosition: ClockPosition.left,
        landscapeBoardPosition: LandscapeBoardPosition.right,
        pieceShiftMethod: PieceShiftMethod.drag,
        moveOnRelease: true,
        castlingMethod: CastlingMethod.kingTwoSquares,
        moveListDisplay: false,
        premoves: false,
        confirmResignAndDraw: false,
        enableShapeDrawings: false,
        magnifyDraggedPiece: false,
        dragTargetKind: DragTargetKind.square,
        shapeColor: ShapeColor.red,
        showBorder: true,
        brightness: 1.2,
        hue: 45.0,
      );

      final json = prefs.toJson();

      expect(json['pieceSet'], 'merida');
      expect(json['boardTheme'], 'wood');
      expect(json['immersiveModeWhilePlaying'], isTrue);
      expect(json['hapticFeedback'], isFalse);
      expect(json['materialDifferenceFormat'], 'capturedPieces');
      expect(json['clockPosition'], 'left');
      expect(json['landscapeBoardPosition'], 'right');
      expect(json['pieceShiftMethod'], 'drag');
      expect(json['moveOnRelease'], isTrue);
      expect(json['castlingMethod'], 'kingTwoSquares');
      expect(json['moveListDisplay'], isFalse);
      expect(json['premoves'], isFalse);
      expect(json['confirmResignAndDraw'], isFalse);
      expect(json['enableShapeDrawings'], isFalse);
      expect(json['magnifyDraggedPiece'], isFalse);
      expect(json['dragTargetKind'], 'square');
      expect(json['shapeColor'], 'red');
      expect(json['showBorder'], isTrue);
      expect(json['brightness'], 1.2);
      expect(json['hue'], 45.0);
      expect(BoardPrefs.fromJson(json), prefs);
    });

    test('fromJson falls back per-field for unknown enum names', () {
      final prefs = BoardPrefs.fromJson({
        'pieceSet': 'notAPieceSet',
        'boardTheme': 'notABoardTheme',
        'materialDifferenceFormat': 'notAFormat',
        'clockPosition': 'notAClockPosition',
        'landscapeBoardPosition': 'notALandscapeBoardPosition',
        'pieceShiftMethod': 'notAPieceShiftMethod',
        'castlingMethod': 'notACastlingMethod',
        'dragTargetKind': 'notADragTargetKind',
        'shapeColor': 'notAShapeColor',
        'hapticFeedback': true,
        'showLegalMoves': true,
        'boardHighlights': true,
        'coordinates': true,
        'pieceAnimation': true,
      });

      expect(prefs.pieceSet, PieceSet.cburnett);
      expect(prefs.boardTheme, BoardTheme.diagram);
      expect(prefs.materialDifferenceFormat, MaterialDifferenceFormat.materialDifference);
      expect(prefs.clockPosition, ClockPosition.right);
      expect(prefs.landscapeBoardPosition, LandscapeBoardPosition.left);
      expect(prefs.pieceShiftMethod, PieceShiftMethod.either);
      expect(prefs.castlingMethod, CastlingMethod.kingOverRook);
      expect(prefs.dragTargetKind, DragTargetKind.circle);
      expect(prefs.shapeColor, ShapeColor.green);
    });

    test('fromJson omits defaulted keys using their documented defaults', () {
      final prefs = BoardPrefs.fromJson({
        'hapticFeedback': false,
        'showLegalMoves': false,
        'boardHighlights': false,
        'coordinates': false,
        'pieceAnimation': false,
      });

      expect(prefs.pieceSet, PieceSet.cburnett);
      expect(prefs.boardTheme, BoardTheme.diagram);
      expect(prefs.moveOnRelease, isFalse);
      expect(prefs.moveListDisplay, isTrue);
      expect(prefs.premoves, isTrue);
      expect(prefs.confirmResignAndDraw, isTrue);
      expect(prefs.enableShapeDrawings, isTrue);
      expect(prefs.magnifyDraggedPiece, isTrue);
      expect(prefs.showBorder, isFalse);
      expect(prefs.brightness, kBoardDefaultBrightnessFilter);
      expect(prefs.hue, kBoardDefaultHueFilter);
      expect(prefs.immersiveModeWhilePlaying, isNull);
    });

    test('brightness outside [0.2, 1.4] is rejected by the constructor assert', () {
      expect(() => BoardPrefs.defaults.copyWith(brightness: 0.1), throwsA(isA<AssertionError>()));
      expect(() => BoardPrefs.defaults.copyWith(brightness: 1.5), throwsA(isA<AssertionError>()));
      expect(
        () => BoardPrefs.fromJson({
          'hapticFeedback': true,
          'showLegalMoves': true,
          'boardHighlights': true,
          'coordinates': true,
          'pieceAnimation': true,
          'brightness': 0.1,
        }),
        throwsA(isA<AssertionError>()),
      );
    });

    test('brightness bounds are inclusive', () {
      expect(BoardPrefs.defaults.copyWith(brightness: 0.2).brightness, 0.2);
      expect(BoardPrefs.defaults.copyWith(brightness: 1.4).brightness, 1.4);
    });
  });

  group('pieceAnimationDuration', () {
    test('is 150ms when piece animation is enabled', () {
      expect(BoardPrefs.defaults.pieceAnimationDuration, const Duration(milliseconds: 150));
    });

    test('is zero when piece animation is disabled', () {
      expect(
        BoardPrefs.defaults.copyWith(pieceAnimation: false).pieceAnimationDuration,
        Duration.zero,
      );
    });
  });

  group('ShapeColor', () {
    test('maps to the lila shape colours with 0xAA alpha', () {
      // lila colours with 0xAA alpha (source builds Color(0xRRGGBB).withAlpha(0xAA)).
      expect(ShapeColor.green.color, const Color(0xAA15781B));
      expect(ShapeColor.red.color, const Color(0xAA882020));
      expect(ShapeColor.blue.color, const Color(0xAA003088));
      expect(ShapeColor.yellow.color, const Color(0xAAe68f00));
    });
  });

  group('BoardTheme', () {
    test('exposes human-readable labels and gif api names', () {
      expect(BoardTheme.diagram.label, 'Diagram');
      expect(BoardTheme.diagram.gifApiName, 'brown');
      expect(BoardTheme.wood2.label, 'Wood 2');
      expect(BoardTheme.wood2.gifApiName, 'wood2');
      expect(BoardTheme.pinkPyramid.label, 'Pink');
      expect(BoardTheme.pinkPyramid.gifApiName, 'pink');
      expect(BoardTheme.horsey.label, 'Horsey');
      expect(BoardTheme.horsey.gifApiName, 'horsey');
    });

    test('SRS-backed themes are exactly diagram, system and brown', () {
      expect(BoardTheme.diagram.usesSrsBoard, isTrue);
      expect(BoardTheme.system.usesSrsBoard, isTrue);
      expect(BoardTheme.brown.usesSrsBoard, isTrue);

      expect(BoardTheme.wood.usesSrsBoard, isFalse);
      expect(BoardTheme.blue.usesSrsBoard, isFalse);
      expect(BoardTheme.horsey.usesSrsBoard, isFalse);
    });

    test('colors map to the chessground schemes', () {
      expect(BoardTheme.diagram.colors, same(ChessboardColorScheme.brown));
      expect(BoardTheme.brown.colors, same(ChessboardColorScheme.brown));
      expect(BoardTheme.wood.colors, same(ChessboardColorScheme.wood));
      expect(BoardTheme.blue.colors, same(ChessboardColorScheme.blue));
    });
  });

  group('MaterialDifferenceFormat', () {
    test('only hidden is not visible', () {
      expect(MaterialDifferenceFormat.materialDifference.visible, isTrue);
      expect(MaterialDifferenceFormat.capturedPieces.visible, isTrue);
      expect(MaterialDifferenceFormat.hidden.visible, isFalse);
    });
  });

  group('BoardPreferences notifier', () {
    setUpAll(TestLichessBinding.ensureInitialized);

    setUp(() async {
      TestLichessBinding.instance.reset();
      await TestLichessBinding.instance.sharedPreferences.clear();
    });

    test('build() returns defaults when nothing is stored', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(boardPreferencesProvider), BoardPrefs.defaults);
    });

    test('setPieceSet updates state and persists under preferences.board', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(boardPreferencesProvider.notifier).setPieceSet(PieceSet.merida);

      expect(container.read(boardPreferencesProvider).pieceSet, PieceSet.merida);
      final stored = TestLichessBinding.instance.sharedPreferences.getString(
        PrefCategory.board.storageKey,
      );
      expect(stored, isNotNull);
      expect((jsonDecode(stored!) as Map<String, dynamic>)['pieceSet'], 'merida');
    });

    test('toggles update state and persist their new values', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(boardPreferencesProvider.notifier);

      await notifier.togglePremoves();
      await notifier.toggleShowLegalMoves();

      expect(container.read(boardPreferencesProvider).premoves, isFalse);
      expect(container.read(boardPreferencesProvider).showLegalMoves, isFalse);

      final stored =
          jsonDecode(
                TestLichessBinding.instance.sharedPreferences.getString(
                  PrefCategory.board.storageKey,
                )!,
              )
              as Map<String, dynamic>;
      expect(stored['premoves'], isFalse);
      expect(stored['showLegalMoves'], isFalse);
    });

    test('saved preferences survive a fresh provider build', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(boardPreferencesProvider.notifier);

      await notifier.setPieceSet(PieceSet.merida);
      await notifier.togglePremoves();
      await notifier.adjustColors(brightness: 1.2, hue: 90.0);

      final fresh = ProviderContainer();
      addTearDown(fresh.dispose);
      final prefs = fresh.read(boardPreferencesProvider);

      expect(prefs.pieceSet, PieceSet.merida);
      expect(prefs.premoves, isFalse);
      expect(prefs.brightness, 1.2);
      expect(prefs.hue, 90.0);
    });

    test('adjustColors keeps the untouched channel', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(boardPreferencesProvider.notifier);

      await notifier.adjustColors(brightness: 1.2);

      expect(container.read(boardPreferencesProvider).brightness, 1.2);
      expect(container.read(boardPreferencesProvider).hue, kBoardDefaultHueFilter);
    });

    test('corrupted stored blob falls back to defaults and is backed up', () async {
      const garbage = '{not valid json';
      final prefs = TestLichessBinding.instance.sharedPreferences;
      await prefs.setString(PrefCategory.board.storageKey, garbage);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(boardPreferencesProvider), BoardPrefs.defaults);
      expect(prefs.getString('${PrefCategory.board.storageKey}.corrupt-backup'), garbage);
    });
  });
}
