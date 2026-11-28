import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import 'color_item.dart';
import 'add_color_button.dart';

class MultiColorPicker extends StatefulWidget {
  final List<Color> initialColors;
  final ValueChanged<List<Color>> onChanged;
  final int maxColors;

  const MultiColorPicker({
    super.key,
    this.initialColors = const [],
    required this.onChanged,
    this.maxColors = 5,
  });

  @override
  State<MultiColorPicker> createState() => _MultiColorPickerState();
}

class _MultiColorPickerState extends State<MultiColorPicker> {
  late List<Color> selectedColors;

  @override
  void initState() {
    super.initState();

    selectedColors = List<Color>.from(
      widget.initialColors,
    );
  }

  Future<void> _pickColor() async {
    if (selectedColors.length >= widget.maxColors) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You can select maximum ${widget.maxColors} colors',
          ),
        ),
      );
      return;
    }

    Color pickerColor = Colors.blue;

    final result = await showDialog<Color>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Color'),
          content: ColorPicker(
            color: pickerColor,
            onColorChanged: (Color color) {
              pickerColor = color;
            },
            pickersEnabled: const {
              ColorPickerType.wheel: true,
              ColorPickerType.accent: false,
              ColorPickerType.primary: false,
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  pickerColor,
                );
              },
              child: const Text('Select'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedColors.add(result);
      });

      widget.onChanged(
        List<Color>.from(selectedColors),
      );
    }
  }

  void _removeColor(int index) {
    setState(() {
      selectedColors.removeAt(index);
    });

    widget.onChanged(
      List<Color>.from(selectedColors),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Naad Colors',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ...List.generate(
              selectedColors.length,
                  (index) {
                return ColorItem(
                  color: selectedColors[index],
                  onRemove: () => _removeColor(index),
                );
              },
            ),

            if (selectedColors.length < widget.maxColors)
              AddColorButton(
                onTap: _pickColor,
              ),
          ],
        ),
      ],
    );
  }
}