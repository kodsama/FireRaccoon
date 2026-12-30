import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sv = lookupAppLocalizations(const Locale('sv'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  test('a recorded deletion reads in the language it was made in', () {
    expect(sv.historyDetailAccountDeleted('Kassa'), 'Konto "Kassa" raderat');
    expect(
      fr.historyDetailAccountDeleted('Kassa'),
      'Compte supprimé « Kassa »',
    );
  });

  test('a revert is marked in the reader language', () {
    expect(
      sv.historyRevertedText('Konto raderat'),
      'Återställd: Konto raderat',
    );
    expect(
      fr.historyRevertedText('Compte supprimé'),
      'Annulé : Compte supprimé',
    );
  });

  test('a history title names its type in the reader language', () {
    expect(sv.undoActionTypeAccountDelete, 'Konto raderat');
    expect(fr.undoActionTypeAccountDelete, 'Compte supprimé');
  });
}
