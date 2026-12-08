import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';

/// Campo de texto de Lúa (PLAN.md §4.4).
///
/// - Radio 14 px; borde normal 1.5 px `border.interactive`; foco 2 px `focus`;
///   error 2 px crítico con mensaje de 12 px.
/// - Label de 14 px; hint en `ink.tertiary`.
/// - Privado por defecto (PLAN.md: `enableIMEPersonalizedLearning: false`,
///   `enableSuggestions: false`, `autocorrect: false`), coherente con la
///   postura de privacidad del resto de la app.
class LuaTextField extends StatelessWidget {
  const LuaTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.textInputAction,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;

  /// Mensaje de error inline: muestra el borde crítico y el texto de 12 px.
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final bright = Theme.of(context).brightness;
    final interactive = LuaTokens.borderInteractiveOf(bright);
    final focusColor = LuaTokens.focusOf(bright);
    final critical = LuaTokens.semanticCriticalOf(bright);
    final tertiary = LuaTokens.inkTertiaryOf(bright);

    final normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: interactive, width: 1.5),
    );
    final focusBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: focusColor, width: 2),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: critical.on, width: 2),
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: minLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      enableIMEPersonalizedLearning: false,
      enableSuggestions: false,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        labelStyle: const TextStyle(fontSize: 14),
        hintStyle: TextStyle(fontSize: 14, color: tertiary),
        errorStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: critical.on,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: LuaSpacing.lg,
          vertical: LuaSpacing.lg,
        ),
        border: normalBorder,
        enabledBorder: normalBorder,
        disabledBorder: normalBorder,
        focusedBorder: focusBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
    );
  }
}
