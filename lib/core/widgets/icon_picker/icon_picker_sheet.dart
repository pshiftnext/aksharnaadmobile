import 'package:flutter/material.dart';

class IconPickerSheet extends StatefulWidget {
  final List<IconData> icons;
  final IconData? selectedIcon;

  const IconPickerSheet({super.key,
    required this.icons,
    required this.selectedIcon,
  });

  @override
  State<IconPickerSheet> createState() =>
      _IconPickerSheetState();
}

class _IconPickerSheetState
    extends State<IconPickerSheet> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final filteredIcons = widget.icons.where((icon) {
      return true;
    }).toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Icon',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: filteredIcons.length,
                itemBuilder: (context, index) {
                  final icon = filteredIcons[index];

                  final isSelected =
                      widget.selectedIcon?.codePoint ==
                          icon.codePoint;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(context, icon);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration:
                      const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF203666)
                            .withValues(alpha: 0.12)
                            : Colors.grey.shade100,
                        borderRadius:
                        BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF203666)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 28,
                        color: isSelected
                            ? const Color(0xFF203666)
                            : Colors.grey.shade700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}