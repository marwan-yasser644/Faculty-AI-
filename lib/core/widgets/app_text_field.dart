import 'package:flutter/material.dart';

import '../utils/format.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.helper,
    this.validator,
    this.isPassword = false,
    this.isLast = false,
    this.onSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.autofillHints,
    this.isCode = false,
    this.error,
    this.onChanged,
    this.scrollPadding = 24,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final String? helper;
  final String? Function(String value)? validator;
  final bool isPassword;
  final bool isLast;
  final VoidCallback? onSubmitted;
  final int maxLines;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  /// Codes and passwords are always written left to right.
  final bool isCode;

  /// A problem that the server found. The validator finds the others.
  final String? error;
  final VoidCallback? onChanged;

  /// How much below the field stays visible above the keyboard.
  final double scrollPadding;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isHidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final isCode = widget.isCode || widget.isPassword;
    return TextFormField(
      controller: widget.controller,
      forceErrorText: widget.error,
      onChanged: (_) => widget.onChanged?.call(),
      scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, widget.scrollPadding),
      obscureText: _isHidden,
      autocorrect: !isCode,
      enableSuggestions: !isCode,
      textDirection: isCode ? TextDirection.ltr : null,
      textAlign: isCode && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      autofillHints: widget.autofillHints,
      textInputAction: widget.maxLines > 1
          ? TextInputAction.newline
          : widget.isLast
          ? TextInputAction.done
          : TextInputAction.next,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      validator: (value) => widget.validator?.call(value ?? ''),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        alignLabelWithHint: widget.maxLines > 1,
        prefixIcon: widget.icon == null ? null : Icon(widget.icon),
        suffixIcon: !widget.isPassword
            ? null
            : IconButton(
                tooltip: _isHidden ? context.l10n.showPassword : context.l10n.hidePassword,
                icon: Icon(_isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _isHidden = !_isHidden),
              ),
      ),
    );
  }
}
