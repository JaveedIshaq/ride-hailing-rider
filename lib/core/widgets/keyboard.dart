import 'package:flutter/widgets.dart';

/// Closes the soft keyboard. Call it first in every form submit,
/// before any await, so the keyboard does not hide the result.
void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
