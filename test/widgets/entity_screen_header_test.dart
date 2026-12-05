import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/widgets/entity_screen_header.dart';
import 'package:fireraccoon/theme/app_theme.dart';

import '../helpers/screen_test_app.dart';

void main() {
  testWidgets(
    'EntityScreenHeader keeps title readable with many trailing actions',
    (tester) async {
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: SizedBox(
            width: 900,
            child: EntityScreenHeader(
              title: 'Transactions',
              subtitle: 'Showing 960 of 1957 transactions',
              createLabel: 'New transaction',
              onCreate: () {},
              trailing: List.generate(
                6,
                (index) => OutlinedButton(
                  onPressed: () {},
                  child: Text('Action $index'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final titleBox = tester.getSize(find.text('Transactions'));
      expect(titleBox.width, greaterThan(80));
      expect(find.text('Showing 960 of 1957 transactions'), findsOneWidget);
    },
  );

  testWidgets('EntityScreenHeader stays full width inside CustomScrollView', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(30),
              sliver: SliverToBoxAdapter(
                child: EntityScreenHeader(
                  title: 'Transactions',
                  subtitle: 'Showing 103 of 1957 transactions',
                  createLabel: 'New transaction',
                  onCreate: () {},
                  trailing: [
                    _toolbarChip('Balance: N/A'),
                    _toolbarChip('Filter Account'),
                    _toolbarChip('Group By'),
                    _toolbarChip('All transactions'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    final titleBox = tester.getSize(find.text('Transactions'));
    expect(titleBox.width, greaterThan(120));
    expect(find.text('Showing 103 of 1957 transactions'), findsOneWidget);
  });

  testWidgets('EntityScreenHeader wraps chips so no label is clipped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(834, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: EntityScreenHeader(
          title: 'Transactions',
          trailing: [
            for (final l in [
              'Balance: N/A',
              'Filter Account',
              'Group By',
              'Missing information',
              'All transactions',
              'Some other filter',
            ])
              _toolbarChip(l),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byType(Wrap), findsOneWidget);
    expect(tester.getRect(find.text('Some other filter')).right, lessThan(834));
  });

  testWidgets('create button label uses the bundled body font', (tester) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: EntityScreenHeader(
          title: 'Accounts',
          createLabel: 'Account',
          onCreate: () {},
        ),
      ),
    );
    await tester.pump();

    final style = DefaultTextStyle.of(tester.element(find.text('Account')));
    expect(style.style.fontFamily, AppTypography.bodyFont);
  });
}

Widget _toolbarChip(String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(label),
  );
}
