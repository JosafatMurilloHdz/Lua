import 'package:flutter/material.dart';

/// Campo de texto con teclado incógnito (`enableIMEPersonalizedLearning: false`)
/// para impedir que el teclado de Android aprenda o sugiera palabras íntimas en otras apps.
class IncognitoTextField extends StatelessWidget {
  const IncognitoTextField({
    super.key,
    this.controller,
    this.decoration,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.textInputAction,
  });

  final TextEditingController? controller;
  final InputDecoration? decoration;
  final int? maxLines;
  final int? minLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: decoration,
      maxLines: maxLines,
      minLines: minLines,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      textInputAction: textInputAction,
      enableIMEPersonalizedLearning: false,
      enableSuggestions: !obscureText,
      autocorrect: !obscureText,
    );
  }
}
