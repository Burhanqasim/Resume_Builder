import 'package:flutter/material.dart';

class AppTextFormField extends StatelessWidget {
  const AppTextFormField({
    super.key,
    required this.hintText,
    this.validator,
    this.prefixIcon,
    this.onSaved,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
  });

  final String hintText;
  final int maxLines;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        maxLines: maxLines,
        decoration: InputDecoration(
          filled: true,
          fillColor: Color(0xFF003366).withValues(alpha: 0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          hintText: hintText,
          hintStyle: TextStyle(
            color: Color(0xFF003366).withValues(alpha: 0.5),
            fontSize: 16,
          ),
            prefixIcon: prefixIcon!= null ? Icon(prefixIcon, color: Color(0xFF003366),):null,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
        ),
        validator: validator,
        onSaved: onSaved,
        keyboardType: keyboardType,
        obscureText: obscureText,
      ),
    );
  }
}
