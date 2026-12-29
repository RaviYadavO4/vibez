import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

void main() {
  group('VIBEZ UI & Extension Tests', () {
    test('DurationFormatX formats seconds into MM:SS accurately', () {
      expect(const Duration(seconds: 65).toMmSs, '01:05');
      expect(const Duration(minutes: 3, seconds: 42).toMmSs, '03:42');
      expect(Duration.zero.toMmSs, '00:00');
    });

    test('StringHelperX extracts uppercase initial safely', () {
      expect('vibez'.initialLetter, 'V');
      expect(''.initialLetter, 'V');
    });

    testWidgets(
      'VibezSectionHeader renders title and triggers action callback',
      (tester) async {
        bool tapped = false;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: VibezSectionHeader(
                  title: 'Trending Songs',
                  actionLabel: 'See all',
                  onActionTap: () => tapped = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Trending Songs'), findsOneWidget);
        expect(find.text('See all'), findsOneWidget);

        await tester.tap(find.text('See all'));
        await tester.pump();
        expect(tapped, isTrue);
      },
    );
  });
}
