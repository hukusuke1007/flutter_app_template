import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:material_ui/material_ui.dart';

extension SelectableLinkifyExtension on SelectableLinkify {
  static Widget defaultContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    return AdaptiveTextSelectionToolbar.editableText(
      editableTextState: editableTextState,
    );
  }
}
