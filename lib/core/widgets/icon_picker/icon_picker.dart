import 'package:flutter/material.dart';

import 'icon_picker_sheet.dart';

class IconPicker extends StatefulWidget {
  final IconData? initialIcon;
  final ValueChanged<IconData> onChanged;

  const IconPicker({
    super.key,
    this.initialIcon,
    required this.onChanged,
  });

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  IconData? selectedIcon;

  final List<IconData> icons = [
    Icons.local_fire_department_rounded,
    Icons.music_note_rounded,
    Icons.self_improvement_rounded,
    Icons.menu_book_rounded,
    Icons.graphic_eq_rounded,
    Icons.auto_stories_rounded,
    Icons.celebration_rounded,
    Icons.favorite_rounded,
    Icons.music_video_rounded,
    Icons.queue_music,
    Icons.audiotrack_rounded,
    Icons.multitrack_audio,
  ];

  @override
  void initState() {
    super.initState();
    selectedIcon = widget.initialIcon;
  }

  Future<void> _showIconPicker() async {
    final result = await showModalBottomSheet<IconData>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return IconPickerSheet(
          icons: icons,
          selectedIcon: selectedIcon,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedIcon = result;
      });

      widget.onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'New Naad Icon',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        InkWell(
          onTap: _showIconPicker,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF203666)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: selectedIcon == null
                      ? const Icon(
                    Icons.add,
                    color: Color(0xFF203666),
                  )
                      : Icon(
                    selectedIcon,
                    color: const Color(0xFF203666),
                    size: 28,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    selectedIcon == null
                        ? 'Select Icon'
                        : 'Change Icon',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}