import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/l10n/l10n_extensions.dart';
import 'package:fireraccoon/models/side_menu_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sv = lookupAppLocalizations(const Locale('sv'));

  SideMenuGroup group(String id, String title) =>
      SideMenuGroup(id: id, title: title, iconName: 'folder');

  test('a default section name is shown in the reader language', () {
    final money = SideMenuConfig.defaultConfig.nodes
        .map((n) => n.group!)
        .firstWhere((g) => g.id == 'group_money');
    expect(localizedSideMenuGroupTitle(sv, money), sv.navGroupMoney);
    expect(localizedSideMenuGroupTitle(sv, money), isNot('Your money'));
  });

  test('a section the person renamed is shown as typed', () {
    final renamed = group('group_money', 'Min ekonomi, egen text');
    expect(localizedSideMenuGroupTitle(sv, renamed), 'Min ekonomi, egen text');
  });

  test('a default name renamed to another default name keeps its own text', () {
    final moved = group('group_places', 'Your money');
    expect(localizedSideMenuGroupTitle(sv, moved), 'Your money');
  });

  test('icon labels follow the reader language', () {
    expect(localizedSideMenuIconLabel(sv, 'folder'), sv.sideMenuIconFolder);
    expect(localizedSideMenuIconLabel(sv, 'folder'), isNot('Folder'));
    expect(localizedSideMenuIconLabel(sv, 'unknown-icon'), 'unknown-icon');
  });
}
