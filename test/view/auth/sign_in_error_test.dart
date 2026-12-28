import 'package:chess_srs/src/model/auth/auth_repository.dart';
import 'package:chess_srs/src/view/auth/sign_in_error.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

final _mutation = Mutation<void>();

Future<void> pump(
  WidgetTester tester, {
  required Future<void> Function(MutationTransaction) cb,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: Consumer(
      builder: (context, ref, _) {
        ref.listen(
          _mutation,
          (_, next) => showSignInErrorSnackBar(context, next),
        );
        return ElevatedButton(
          onPressed: () {
            _mutation.run(ref, cb).ignore();
          },
          child: const Text('Run'),
        );
      },
    ),
  );
  await tester.pumpWidget(app);
}

void main() {
  group('showSignInErrorSnackBar', () {
    testWidgets('shows an error snackbar for a sign-in failure', (
      tester,
    ) async {
      await pump(tester, cb: (_) async => throw Exception('oauth failed'));

      await tester.tap(find.text('Run'));
      // Let the mutation future settle and the snackbar animate in.
      await tester.pump();
      await tester.pump();

      expect(find.text('Something went wrong.'), findsOneWidget);
    });

    testWidgets('does not show a snackbar when sign-in is cancelled', (
      tester,
    ) async {
      await pump(
        tester,
        cb: (_) async => throw const SignInCancelledException(),
      );

      await tester.tap(find.text('Run'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
