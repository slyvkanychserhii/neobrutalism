import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

const List<NeoTableColumn> _columns = [
  NeoTableColumn(label: 'Task', flex: 2),
  NeoTableColumn(label: 'Area'),
  NeoTableColumn(label: 'Min', numeric: true),
];

final List<NeoTableRow> _rows = [
  NeoTableRow.text(const ['Write the report', 'Work', '90']),
  NeoTableRow.text(const ['Run', 'Health', '45']),
  NeoTableRow.text(const ['Call', 'Family']),
];

Widget _table({
  int? sortColumn,
  bool ascending = true,
  void Function(int, {required bool ascending})? onSort,
  bool scrollable = false,
  double width = 360,
}) => navigatorApp(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: NeoTable(
        columns: _columns,
        rows: _rows,
        sortColumn: sortColumn,
        sortAscending: ascending,
        onSort: onSort,
        scrollable: scrollable,
      ),
    ),
  ),
);

void main() {
  testWidgets('headers in capitals, rows in turn, a missing cell empty', (
    tester,
  ) async {
    await tester.pumpWidget(_table());
    expect(find.text('TASK'), findsOneWidget);
    expect(find.text('MIN'), findsOneWidget);
    expect(find.text('Write the report'), findsOneWidget);
    expect(find.byType(TableRow), findsNothing);
    final table = tester.widget<Table>(find.byType(Table));
    expect(table.children, hasLength(4));
    final c = NeoThemeData.light().colors;
    expect((table.children[1].decoration! as BoxDecoration).color, c.surface);
    expect(
      (table.children[2].decoration! as BoxDecoration).color,
      c.background,
    );
    expect((table.children[0].decoration! as BoxDecoration).color, c.inverse);
  });

  testWidgets('numbers line up at the end; words are not broken', (
    tester,
  ) async {
    await tester.pumpWidget(_table(width: 260));
    final ninety = tester.getRect(find.text('90'));
    final fortyFive = tester.getRect(find.text('45'));
    expect(ninety.right, moreOrLessEquals(fortyFive.right));
    final header = tester.getRect(find.text('MIN'));
    expect(ninety.right, moreOrLessEquals(header.right, epsilon: 1));
    // "report" fits on a line of its own.
    final report = tester.getSize(find.text('Write the report'));
    expect(report.height, greaterThan(30));
    final family = tester.getSize(find.text('Family'));
    expect(family.height, lessThan(30));
  });

  testWidgets('a header sorts by its column: up first, then down', (
    tester,
  ) async {
    final log = <String>[];
    void sort(int column, {required bool ascending}) =>
        log.add('$column $ascending');
    await tester.pumpWidget(_table(sortColumn: 2, onSort: sort));
    expect(find.byIcon(NeoIcons.arrowUpward), findsOneWidget);
    await tester.tap(find.text('MIN'));
    await tester.tap(find.text('TASK'));
    await tester.pumpWidget(
      _table(sortColumn: 2, ascending: false, onSort: sort),
    );
    expect(find.byIcon(NeoIcons.arrowDownward), findsOneWidget);
    await tester.tap(find.text('MIN'));
    expect(log, ['2 false', '0 true', '2 true']);
  });

  testWidgets('the keyboard sorts too', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(
      _table(onSort: (column, {required ascending}) => log.add(column)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(log, [1]);
  });

  testWidgets('without onSort the headers are not buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_table(sortColumn: 0));
    expect(find.byType(NeoInteraction), findsNothing);
    final task = tester.getSemantics(find.text('TASK'));
    expect(task.flagsCollection.isHeader, isTrue);
    expect(task.value, 'sorted ascending');
    handle.dispose();
  });

  testWidgets('a sortable header is read as a button with its order', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _table(
        sortColumn: 2,
        ascending: false,
        onSort: (_, {required ascending}) {},
      ),
    );
    final min = tester
        .getSemantics(find.bySemanticsLabel('Min'))
        .getSemanticsData();
    expect(min.value, 'sorted descending');
    expect(min.flagsCollection.isButton, isTrue);
    expect(min.flagsCollection.isHeader, isTrue);
    handle.dispose();
  });

  testWidgets('scrollable: columns as wide as their content, scrolling '
      'sideways', (tester) async {
    await tester.pumpWidget(_table(scrollable: true, width: 200));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.getSize(find.text('Write the report')).height, lessThan(30));
    await tester.drag(find.byType(NeoTable), const Offset(-300, 0));
    await tester.pump();
    expect(tester.getRect(find.text('MIN')).right, lessThanOrEqualTo(200));
  });
}
