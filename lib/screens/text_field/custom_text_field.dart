import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final String hint;
  final int?maxLine;
  final VoidCallback? onSend;
  final TextEditingController controller;

  const CustomTextField({super.key,this.onSend,this.maxLine,required this.controller,required this.hint});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      maxLines: widget.maxLine,
      controller: widget.controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Colors.white24),
          filled: true,
          fillColor: Colors.white10,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      );
  }
}
