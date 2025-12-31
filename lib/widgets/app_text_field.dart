import 'package:flutter/material.dart';

enum TextFieldVariant {
  filled,
  outlined,
  underlined,
}

enum TextFieldSize {
  small,
  medium,
  large,
}

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextFieldVariant variant;
  final TextFieldSize size;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function(String?)? onSaved;
  final Function()? onTap;
  final Function()? onEditingComplete;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool expands;
  final EdgeInsetsGeometry? contentPadding;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.variant = TextFieldVariant.outlined,
    this.size = TextFieldSize.medium,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onTap,
    this.onEditingComplete,
    this.textInputAction,
    this.focusNode,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.expands = false,
    this.contentPadding,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  EdgeInsetsGeometry _getContentPadding() {
    if (widget.contentPadding != null) return widget.contentPadding!;

    double horizontalPadding;
    double verticalPadding;

    switch (widget.size) {
      case TextFieldSize.small:
        horizontalPadding = 12;
        verticalPadding = 8;
        break;
      case TextFieldSize.medium:
        horizontalPadding = 16;
        verticalPadding = 12;
        break;
      case TextFieldSize.large:
        horizontalPadding = 20;
        verticalPadding = 16;
        break;
    }

    return EdgeInsets.symmetric(
      horizontal: horizontalPadding,
      vertical: verticalPadding,
    );
  }

  InputBorder _getBorder(Color color, {double width = 1}) {
    switch (widget.variant) {
      case TextFieldVariant.filled:
        return InputBorder.none;
      case TextFieldVariant.outlined:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
      case TextFieldVariant.underlined:
        return UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      keyboardType: widget.keyboardType,
      obscureText: _obscureText,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.expands ? null : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      expands: widget.expands,
      onChanged: widget.onChanged,
      onSaved: widget.onSaved,
      onTap: widget.onTap,
      onEditingComplete: widget.onEditingComplete,
      validator: widget.validator,
      style: TextStyle(
        color: widget.enabled ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.38),
        fontSize: widget.size == TextFieldSize.small ? 14 : 16,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helperText,
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: _focusNode.hasFocus
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.6),
                size: 20,
              )
            : null,
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: colorScheme.onSurface.withOpacity(0.6),
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : widget.suffixIcon != null
                ? Icon(
                    widget.suffixIcon,
                    color: colorScheme.onSurface.withOpacity(0.6),
                    size: 20,
                  )
                : null,
        prefix: widget.prefix,
        suffix: widget.suffix,
        filled: widget.variant == TextFieldVariant.filled,
        fillColor: widget.variant == TextFieldVariant.filled
            ? colorScheme.surfaceVariant
            : null,
        contentPadding: _getContentPadding(),
        border: _getBorder(colorScheme.outline),
        enabledBorder: _getBorder(colorScheme.outline),
        focusedBorder: _getBorder(colorScheme.primary, width: 2),
        errorBorder: _getBorder(colorScheme.error),
        focusedErrorBorder: _getBorder(colorScheme.error, width: 2),
        disabledBorder: _getBorder(colorScheme.onSurface.withOpacity(0.12)),
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.7),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.5),
          fontSize: 16,
        ),
        helperStyle: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.6),
          fontSize: 12,
        ),
        errorStyle: TextStyle(
          color: colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }
}
