import 'package:flutter/material.dart';

class ModernTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? placeholder;
  final IconData? icon;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final int? maxLines;
  final bool enabled;
  final VoidCallback? onTap;
  final Function(String)? onChanged;
  final TextCapitalization textCapitalization;

  const ModernTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.placeholder,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.maxLines = 1,
    this.enabled = true,
    this.onTap,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<ModernTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          // color: const Color(0xFFF2F3F7), // F2F3F7 background
          // // color: Colors.red, // F2F3F7 background
          // borderRadius: BorderRadius.circular(60), // Subtle rounded corners
          // border: Border.all(
          //   color: const Color(0XFFDEDEDE),
          //   width: 1,
          // )
          ),
      child: TextFormField(
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        obscureText: _obscureText,
        maxLines: widget.maxLines,
        enabled: widget.enabled,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        textCapitalization: widget.textCapitalization,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: widget.hint ?? widget.placeholder,
          hintStyle: TextStyle(
            color:
                const Color(0xFFB1B1B1), // F2F3F7 with opacity for placeholder
            fontSize: 16,
          ),
          prefixIcon: widget.icon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Icon(
                    widget.icon,
                    color: Colors.black.withOpacity(0.6),
                    size: 20,
                  ),
                )
              : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: const BorderSide(
              // color: Color(0XFFB3B3B3),
              color: Color(0XFFDEDEDE),
              width: 1,
              style: BorderStyle.solid,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: const BorderSide(
              // color: Color(0XFFB3B3B3),
              color: Color(0XFF909090),
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 1,
              style: BorderStyle.solid,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          // enabledBorder: InputBorder.none,
          // focusedBorder: InputBorder.none,
          // errorBorder: InputBorder.none,
          // focusedErrorBorder: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 20,
          ),
          suffixIcon: widget.obscureText
              ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: Colors.black.withOpacity(0.6),
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                )
              : null,
        ),
        validator: widget.validator,
      ),
    );
  }
}
