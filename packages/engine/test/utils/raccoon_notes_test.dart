import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

PiggyBank _jar(
  String id, {
  required double target,
  required double current,
  bool active = true,
}) => PiggyBank(
  id: id,
  name: id,
  targetAmount: target,
  currentAmount: current,
  currencyCode: 'SEK',
  currencySymbol: 'kr',
  startDate: DateTime(2026, 1, 1),
  active: active,
);

const _onTrack = BudgetHealth(
  spent: 100,
  budgeted: 400,
  within: 1,
  over: 0,
  pace: -50,
);

const _aheadOfPace = BudgetHealth(
  spent: 500,
  budgeted: 400,
  within: 0,
  over: 1,
  pace: 120,
);

void main() {
  test('no note when nothing needs one', () {
    expect(
      raccoonNotes(
        uncategorisedCount: 0,
        piggyBanks: const [],
        budgets: _onTrack,
      ),
      isEmpty,
    );
  });

  test('uncategorised transactions get a note with their count', () {
    final notes = raccoonNotes(
      uncategorisedCount: 6,
      piggyBanks: const [],
      budgets: _onTrack,
    );

    expect(notes, hasLength(1));
    expect((notes.single as UncategorisedNote).count, 6);
  });

  test('the uncategorised note carries how many fall in the period', () {
    final notes = raccoonNotes(
      uncategorisedCount: 12,
      uncategorisedInPeriod: 1,
      piggyBanks: const [],
      budgets: _onTrack,
    );

    final note = notes.single as UncategorisedNote;
    expect(note.count, 12);
    expect(note.inPeriod, 1);
  });

  test('a budget spending faster than the month gets a note', () {
    final notes = raccoonNotes(
      uncategorisedCount: 0,
      piggyBanks: const [],
      budgets: _aheadOfPace,
    );

    expect(notes, hasLength(1));
    expect((notes.single as BudgetAheadNote).pace, 120);
  });

  test('a budget exactly on pace gets no note', () {
    const onPace = BudgetHealth(
      spent: 200,
      budgeted: 400,
      within: 1,
      over: 0,
      pace: 0,
    );

    expect(
      raccoonNotes(
        uncategorisedCount: 0,
        piggyBanks: const [],
        budgets: onPace,
      ),
      isEmpty,
    );
  });

  test('a jar at 80 percent of its target gets a note', () {
    final notes = raccoonNotes(
      uncategorisedCount: 0,
      piggyBanks: [_jar('Trip', target: 1000, current: 800)],
      budgets: _onTrack,
    );

    expect(notes, hasLength(1));
    final note = notes.single as JarNearTargetNote;
    expect(note.jar.id, 'Trip');
    expect(note.percent, 80);
  });

  test('a jar below 80 percent gets no note', () {
    expect(
      raccoonNotes(
        uncategorisedCount: 0,
        piggyBanks: [_jar('Trip', target: 1000, current: 799)],
        budgets: _onTrack,
      ),
      isEmpty,
    );
  });

  test('a full jar gets no note', () {
    expect(
      raccoonNotes(
        uncategorisedCount: 0,
        piggyBanks: [_jar('Trip', target: 1000, current: 1000)],
        budgets: _onTrack,
      ),
      isEmpty,
    );
  });

  test('an inactive jar or one without a target gets no note', () {
    expect(
      raccoonNotes(
        uncategorisedCount: 0,
        piggyBanks: [
          _jar('Old', target: 1000, current: 950, active: false),
          _jar('Open', target: 0, current: 950),
        ],
        budgets: _onTrack,
      ),
      isEmpty,
    );
  });

  test('the jar nearest its target stands for all the jars', () {
    final notes = raccoonNotes(
      uncategorisedCount: 0,
      piggyBanks: [
        _jar('Car', target: 1000, current: 850),
        _jar('Trip', target: 1000, current: 960),
        _jar('Gift', target: 1000, current: 900),
      ],
      budgets: _onTrack,
    );

    expect(notes, hasLength(1));
    expect((notes.single as JarNearTargetNote).jar.id, 'Trip');
  });

  test('percent rounds down, so 95.9 percent reads as 95', () {
    final notes = raccoonNotes(
      uncategorisedCount: 0,
      piggyBanks: [_jar('Trip', target: 1000, current: 959)],
      budgets: _onTrack,
    );

    expect((notes.single as JarNearTargetNote).percent, 95);
  });

  test('notes come out jar first, then budget pace, then uncategorised', () {
    final notes = raccoonNotes(
      uncategorisedCount: 3,
      piggyBanks: [_jar('Trip', target: 1000, current: 900)],
      budgets: _aheadOfPace,
    );

    expect(notes.map((n) => n.runtimeType).toList(), [
      JarNearTargetNote,
      BudgetAheadNote,
      UncategorisedNote,
    ]);
  });
}
