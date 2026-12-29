import 'package:fireraccoon/models/phone_destinations.dart';
import 'package:fireraccoon/models/side_menu_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SideMenuItem item(String id) => SideMenuConfig.defaultItems[id]!;
  List<String> ids(SideMenuConfig menu) => [
    for (final destination in phoneDestinationsFor(menu)) destination.id,
  ];

  SideMenuNode group(List<SideMenuItem> items, {bool isHidden = false}) =>
      SideMenuNode.group(
        SideMenuGroup(
          id: 'g${items.first.id}',
          title: 'Group',
          iconName: 'folder',
          items: items,
          isHidden: isHidden,
        ),
      );

  test('follows the order of the side menu, with Settings last', () {
    final menu = SideMenuConfig(
      nodes: [
        SideMenuNode.item(item('history')),
        group([item('dashboard'), item('wealth'), item('accounts')]),
      ],
    );

    expect(ids(menu), ['history', 'wealth', 'accounts', 'settings']);
  });

  test('leaves out what is hidden, alone or with its section', () {
    final menu = SideMenuConfig(
      nodes: [
        SideMenuNode.item(item('history').copyWith(isHidden: true)),
        group([item('accounts')], isHidden: true),
        group([item('payees').copyWith(isHidden: true), item('review')]),
      ],
    );

    expect(ids(menu), ['review', 'settings']);
  });

  test('a hidden pin gives way to the first page left', () {
    final visible = phoneDestinationsFor(
      SideMenuConfig(nodes: [SideMenuNode.item(item('accounts'))]),
    );

    expect(pinnedPhoneDestination(visible, 'budgets').id, 'accounts');
    expect(pinnedPhoneDestination(visible, 'settings').id, 'settings');
  });
}
