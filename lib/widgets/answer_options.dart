import 'package:flutter/material.dart';

class AnswerOptions extends StatelessWidget {
  final int minValue;
  final int maxValue;
  final List<int>? values;
  final bool enabled;
  final ValueChanged<int> onAnswerSelected;

  const AnswerOptions({
    super.key,
    required this.minValue,
    required this.maxValue,
    required this.onAnswerSelected,
    this.values,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final answers =
        values ??
        List.generate(maxValue - minValue + 1, (index) => minValue + index);

    return GridView.count(
      crossAxisCount: values == null ? 3 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      mainAxisExtent: 72,

      children: answers.map((value) {
        return ElevatedButton(
          onPressed: enabled ? () => onAnswerSelected(value) : null,

          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),

          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }).toList(),
    );
  }
}
