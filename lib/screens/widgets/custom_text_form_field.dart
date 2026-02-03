import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final TextInputType keyboardType;
  final int maxLines;
  final bool requerido;
  final bool numerico;

  const CustomTextFormField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.requerido = false,
    this.numerico = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: (v) {
        if (requerido && (v == null || v.trim().isEmpty)) {
          return "El parámetro $label es requerido";
        }
        if (numerico && v != null && v.isNotEmpty) {
          final valor = double.tryParse(v);
          if (valor == null) {
            return "El parámetro $label debe ser numérico (puede incluir decimales)";
          }
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label + (requerido ? " *" : ""),
        labelStyle: TextStyle(
          fontWeight: requerido ? FontWeight.bold : FontWeight.normal,
          color: requerido ? Colors.red : Colors.black,
        ),
        hintText: "Ingrese el $label",
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }
}
