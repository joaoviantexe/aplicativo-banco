import 'package:flutter/material.dart';
import 'progress_bar.dart';

class Button extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const Button({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFE5E5E5),
        border: Border(
          top: BorderSide(color: Color(0xBF000000), width: 1.0),
          bottom: BorderSide(color: Color(0xBF000000), width: 1.0),
          left: BorderSide(color: Color(0xBF000000), width: 1.0),
          right: BorderSide(color: Color(0xBF000000), width: 1.0),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const ProgressBar()
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
