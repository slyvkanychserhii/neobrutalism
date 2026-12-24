/// The bridge between the kit and Material, for apps that use Material
/// widgets beside the kit's: `NeoThemeData.toMaterialTheme()` gives a
/// Material theme in the kit's look, `NeoMaterialBridge` puts the kit's
/// theme under a `MaterialApp`, `NeoMaterialBorder` is the kit's bordered
/// shape with a hard shadow for Material widgets, and
/// `NeoMaterialCalendarLabels` takes the calendar's words from Material's
/// localizations.
///
/// It is apart from `package:neobrutalism/neobrutalism.dart`, which needs
/// only the widgets layer; import both.
library;

export 'src/material/neo_material_border.dart';
export 'src/material/neo_material_labels.dart';
export 'src/material/neo_material_theme.dart';
