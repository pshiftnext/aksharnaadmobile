import 'dart:math' as math;

import 'package:flutter/material.dart';

class EditableGridItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isEditing;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const EditableGridItem({
    super.key,
    required this.title,
    required this.icon,
    required this.isEditing,
    required this.onLongPress,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<EditableGridItem> createState() =>
      _IosEditableGridItemState();
}

class _IosEditableGridItemState extends State<EditableGridItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
  }

  @override
  void didUpdateWidget(covariant EditableGridItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isEditing && !oldWidget.isEditing) {
      _shakeController.repeat(reverse: true);
    } else if (!widget.isEditing && oldWidget.isEditing) {
      _shakeController.stop();
      _shakeController.value = 0;
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.onLongPress,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final angle = widget.isEditing
              ? math.sin(_shakeController.value * math.pi * 2) *
              0.035
              : 0.0;

          return Transform.rotate(
            angle: angle,
            child: child,
          );
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB84D)
                          .withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 32,
                      color: const Color(0xFF203666),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // iOS-style red minus button
            Positioned(
              top: -9,
              left: -9,
              child: AnimatedScale(
                scale: widget.isEditing ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: IgnorePointer(
                  ignoring: !widget.isEditing,
                  child: GestureDetector(
                    onTap: widget.onDelete,
                    child: Container(
                      width: 27,
                      height: 27,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.remove,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}