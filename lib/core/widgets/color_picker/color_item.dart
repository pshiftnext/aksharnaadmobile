import 'package:flutter/material.dart';

class ColorItem extends StatelessWidget {
  final Color color;
  final VoidCallback onRemove;

  const ColorItem({super.key,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
            boxShadow: const [
              BoxShadow(
                blurRadius: 5,
                offset: Offset(0, 2),
                color: Colors.black12,
              ),
            ],
          ),
        ),

        Positioned(
          right: -6,
          top: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}