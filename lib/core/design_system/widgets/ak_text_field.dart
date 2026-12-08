import 'package:material_ui/material_ui.dart';

/// A text field with the app's field style. Put it inside a [Form] and pass a
/// validator so mistakes are shown under the field, before any backend call.
class AkTextField extends StatelessWidget {
  const AkTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.helperText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final String? helperText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onFieldSubmitted: onSubmitted,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorMaxLines: 2,
      ),
    );
  }
}

/// Small checks that run before we call the backend.
/// Messages come from the translation file, never from this file.
abstract final class AkValidators {
  static String? required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  static String? email(String? value, String message) {
    if (value == null || value.trim().isEmpty) return null;
    final text = value.trim();
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return pattern.hasMatch(text) ? null : message;
  }

  static String? minLength(String? value, int length, String message) {
    if (value == null || value.isEmpty) return null;
    return value.length >= length ? null : message;
  }
}
