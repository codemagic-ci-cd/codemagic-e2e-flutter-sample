import 'package:flutter/material.dart';

/// Gives a widget a stable test id. e2e's `getByTestId` finds the `identifier`
/// of a Semantics node: the resource id on Android, the accessibility
/// identifier on iOS.
Widget tid(String id, Widget child, {String? label}) =>
    Semantics(identifier: id, label: label, container: true, child: child);

/// Same, for buttons: MergeSemantics folds the identifier into the button's
/// own node so a tap on the id presses the button.
Widget tidButton(String id, Widget child) =>
    MergeSemantics(child: Semantics(identifier: id, child: child));
