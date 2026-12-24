import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/table/neo_table_style.dart';

/// A column of a [NeoTable].
@immutable
class NeoTableColumn {
  /// Creates a column.
  const NeoTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0, 'flex must be positive');

  /// The header's text, shown in capitals.
  final String label;

  /// Whether it holds numbers: lined up at the end, in figures of one
  /// width, and as wide as its content.
  final bool numeric;

  /// Its share of the width left by the numeric columns; never narrower
  /// than its longest word.
  final double flex;
}

/// A row of a [NeoTable]: a widget per column.
@immutable
class NeoTableRow {
  /// Creates a row of widgets, usually texts.
  const NeoTableRow(this.cells);

  /// Creates a row of texts.
  NeoTableRow.text(List<String> texts)
    : cells = [for (final t in texts) Text(t)];

  /// The cells, one per column; missing ones are empty.
  final List<Widget> cells;
}

/// A table of data, as neo_ui's: a header row in the inverse colors, rows
/// in two alternating fills, thin lines between the cells, in a bordered
/// box with a small shadow.
///
/// The columns share the width, numeric ones taking what their figures
/// need, the others by their [NeoTableColumn.flex], wrapping text between
/// words; with [scrollable] every column is as wide as its content and
/// the table scrolls sideways when it is wider than the room.
///
/// With [onSort], a header is a button that sorts by its column: the
/// table does not sort [rows] itself, it calls [onSort] with the column
/// and the new direction, ascending first; [sortColumn] shows an arrow
/// by the header it sorts by, up for [sortAscending]. Screen readers read
/// it with [sortedAscendingLabel] or [sortedDescendingLabel].
class NeoTable extends StatelessWidget {
  /// Creates a table.
  const NeoTable({
    required this.columns,
    required this.rows,
    super.key,
    this.sortColumn,
    this.sortAscending = true,
    this.onSort,
    this.scrollable = false,
    this.sortedAscendingLabel = 'sorted ascending',
    this.sortedDescendingLabel = 'sorted descending',
    this.style,
  });

  /// The columns, from the start.
  final List<NeoTableColumn> columns;

  /// The rows, from the top.
  final List<NeoTableRow> rows;

  /// The column the rows are sorted by; none when null.
  final int? sortColumn;

  /// Whether the rows are sorted from the least up.
  final bool sortAscending;

  /// Called with a column and the direction to sort by it, when its header
  /// is pressed; the headers are not buttons when null.
  final void Function(int column, {required bool ascending})? onSort;

  /// Whether the columns are as wide as their content, the table
  /// scrolling sideways when it does not fit.
  final bool scrollable;

  /// Read by screen readers after the name of a column sorted ascending.
  final String sortedAscendingLabel;

  /// Read by screen readers after the name of a column sorted descending.
  final String sortedDescendingLabel;

  /// Overrides the theme's table style.
  final NeoTableStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTableStyle>([
      style,
      neo.table,
      neoTableDefaults(neo),
    ]);
    final padding = layers.value((s) => s.cellPadding);
    final minHeight = layers.value((s) => s.minRowHeight);
    final divider = BorderSide(
      color: layers.value((s) => s.dividerColor),
      width: layers.value((s) => s.dividerWidth),
    );

    Widget cell(int column, Widget child, TextStyle base) {
      final numeric = columns[column].numeric;
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: padding,
          child: Align(
            alignment: numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: base.copyWith(
                fontFeatures: numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
              textAlign: numeric ? TextAlign.end : TextAlign.start,
              child: child,
            ),
          ),
        ),
      );
    }

    Widget header(int i) => _Header(
      column: columns[i],
      sorted: sortColumn == i,
      ascending: sortAscending,
      sortedLabel: sortAscending ? sortedAscendingLabel : sortedDescendingLabel,
      onSort: onSort == null
          ? null
          : () => onSort!(i, ascending: sortColumn != i || !sortAscending),
      padding: padding,
      minHeight: minHeight,
      style: layers,
    );

    final textColor = layers.value((s) => s.textColor);
    final table = Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      columnWidths: scrollable
          ? null
          : {
              for (var i = 0; i < columns.length; i++)
                i: columns[i].numeric
                    ? const IntrinsicColumnWidth()
                    : _WordSafeFlexColumnWidth(columns[i].flex),
            },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(horizontalInside: divider, verticalInside: divider),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: layers.resolve((s) => s.headerColor, const {}),
          ),
          children: [for (var i = 0; i < columns.length; i++) header(i)],
        ),
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: BoxDecoration(
              color: r.isOdd
                  ? layers.value((s) => s.alternateRowColor)
                  : layers.value((s) => s.rowColor),
            ),
            children: [
              for (var i = 0; i < columns.length; i++)
                cell(
                  i,
                  i < rows[r].cells.length
                      ? rows[r].cells[i]
                      : const SizedBox.shrink(),
                  layers
                      .value(
                        (s) => i == 0 ? s.firstColumnTextStyle : s.textStyle,
                      )
                      .copyWith(color: textColor),
                ),
            ],
          ),
      ],
    );

    final radius = layers.value((s) => s.radius);
    return NeoSurface(
      color: layers.value((s) => s.rowColor),
      borderColor: layers.value((s) => s.borderColor),
      borderWidth: layers.value((s) => s.borderWidth),
      shadowColor: layers.value((s) => s.shadowColor),
      shadowOffset: layers.value((s) => s.shadowOffset),
      radius: radius,
      clipBehavior: radius > 0 ? Clip.antiAlias : Clip.hardEdge,
      child: !scrollable
          ? table
          : LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: table,
                ),
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(IntProperty('sortColumn', sortColumn, defaultValue: null))
      ..add(
        FlagProperty('sortAscending', value: sortAscending, ifFalse: 'desc'),
      )
      ..add(FlagProperty('scrollable', value: scrollable, ifTrue: 'scrolls'));
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.column,
    required this.sorted,
    required this.ascending,
    required this.sortedLabel,
    required this.onSort,
    required this.padding,
    required this.minHeight,
    required this.style,
  });

  final NeoTableColumn column;
  final bool sorted;
  final bool ascending;
  final String sortedLabel;
  final VoidCallback? onSort;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final NeoStyleLayers<NeoTableStyle> style;

  Widget _content(BuildContext context, Set<WidgetState> states) {
    final neo = context.neo;
    final color = style.resolve((s) => s.headerTextColor, states);
    final focused = states.contains(WidgetState.focused);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: minHeight),
          color: style.resolve((s) => s.headerColor, states),
          padding: padding,
          alignment: column.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  column.label.toUpperCase(),
                  textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                  style: style
                      .value((s) => s.headerTextStyle)
                      .copyWith(color: color),
                ),
              ),
              if (sorted)
                Icon(
                  ascending ? NeoIcons.arrowUpward : NeoIcons.arrowDownward,
                  size: style.value((s) => s.sortIconSize),
                  color: color,
                ),
            ],
          ),
        ),
        if (focused)
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(neo.metrics.focusRingGap),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    // On the header's fill, the text's color shows.
                    color: color,
                    width: neo.metrics.focusRingWidth,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final onSort = this.onSort;
    if (onSort == null) {
      return Semantics(
        header: true,
        value: sorted ? sortedLabel : null,
        child: Builder(builder: (context) => _content(context, const {})),
      );
    }
    return MergeSemantics(
      child: Semantics(
        header: true,
        child: NeoInteraction(
          onPressed: onSort,
          semanticLabel: column.label,
          semanticValue: sorted ? sortedLabel : null,
          excludeSemantics: true,
          builder: _content,
        ),
      ),
    );
  }
}

/// A flexible column never narrower than its longest word, so that text
/// wraps between words, never inside one.
class _WordSafeFlexColumnWidth extends TableColumnWidth {
  const _WordSafeFlexColumnWidth(this.value);

  final double value;

  double _longestWord(Iterable<RenderBox> cells) => cells.fold(
    0,
    (m, c) => math.max(m, c.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      _longestWord(cells);

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      _longestWord(cells);

  @override
  double flex(Iterable<RenderBox> cells) => value;
}

/// The built-in table style for [neo]: neo_ui's, the header in the
/// inverse colors, the rows on the surface and the page's color in turn.
@visibleForTesting
NeoTableStyle neoTableDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  return NeoTableStyle(
    // A sortable header hovered or pressed turns primary: the inverse is
    // the accent in the dark theme, so the accent would not show.
    headerColor: WidgetStateProperty.fromMap({
      WidgetState.hovered | WidgetState.pressed: c.primary,
      WidgetState.any: c.inverse,
    }),
    headerTextColor: WidgetStateProperty.fromMap({
      WidgetState.hovered | WidgetState.pressed: c.onPrimary,
      WidgetState.any: c.onInverse,
    }),
    headerTextStyle: t.label,
    rowColor: c.surface,
    alternateRowColor: c.background,
    textColor: c.onSurface,
    textStyle: t.body,
    firstColumnTextStyle: t.bodyStrong,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    dividerColor: c.border,
    dividerWidth: m.borderWidthThin,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    radius: m.radius,
    cellPadding: EdgeInsets.all(s.sm),
    minRowHeight: m.minTapTarget,
    sortIconSize: 16,
  );
}
