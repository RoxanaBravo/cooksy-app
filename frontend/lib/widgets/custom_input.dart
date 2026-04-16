import 'package:flutter/material.dart';

class CustomInput extends StatelessWidget {
  final String hint;
  final String? label;
  final IconData? icon;
  final bool obscureText;
  final TextEditingController? controller;


  const CustomInput({
    super.key,
    required this.hint,
    this.label,
    this.icon,
    this.obscureText = false,
    this.controller,

  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
    );
  }
}