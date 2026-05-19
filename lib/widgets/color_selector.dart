import 'package:flutter/material.dart';

class ColorSelector extends StatelessWidget {
  final List<String> availableColors;
  final String? selectedColor;
  final Function(String) onColorSelected;

  const ColorSelector({
    super.key,
    required this.availableColors,
    required this.selectedColor,
    required this.onColorSelected,
  });

  Map<String, Color> _getColorMap() {
    return {
      'Black': Colors.black,
      'White': Colors.white,
      'Red': Colors.red,
      'Blue': Colors.blue,
      'Gray': Colors.grey,
      'Navy': Colors.blue[900]!,
      'Maroon': Colors.brown,
      'Chalk': Colors.grey[100]!,
      'Green': Colors.green,
      'Pink': Colors.pink,
      'Yellow': Colors.yellow[700]!,
      'Purple': Colors.purple,
      'Beige': Color(0xFFF5F5DC),
      'Gold': Colors.amber,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Color',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: availableColors.map((colorName) {
            bool isSelected = selectedColor == colorName;
            Color color = _getColorMap()[colorName] ?? Colors.grey;
            
            return GestureDetector(
              onTap: () => onColorSelected(colorName),
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.grey[300]!,
                    width: isSelected ? 3 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}