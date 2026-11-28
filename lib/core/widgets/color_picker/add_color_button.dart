import 'package:flutter/material.dart';

class AddColorButton extends StatelessWidget {
  final VoidCallback onTap;

  const AddColorButton({super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade400,
            width: 1.5,
          ),
        ),
        child: const Icon(
          Icons.add,
          size: 24,
        ),
      ),
    );
  }
}