import 'package:flutter/material.dart';

import 'app_style.dart';

class AnswerOptions extends StatefulWidget {
  final int? correctValue;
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
    this.correctValue,
  });

  @override
  State<AnswerOptions> createState() => _AnswerOptionsState();
}

class _AnswerOptionsState extends State<AnswerOptions> {
  int? selected;
  @override
  void didUpdateWidget(covariant AnswerOptions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final answers =
        widget.values ??
        List.generate(
          widget.maxValue - widget.minValue + 1,
          (index) => widget.minValue + index,
        );

    return GridView.count(
      crossAxisCount: widget.values == null ? 3 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      mainAxisExtent: 72,

      children: answers.map((value) {
        final color = widget.enabled || widget.correctValue == null
            ? null
            : value == widget.correctValue
            ? AppStyle.success
            : value == selected
            ? AppStyle.error
            : null;
        return AnimatedScale(
          scale: value == selected && !widget.enabled ? 0.96 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppStyle.motion,
          child: ElevatedButton(
            onPressed: widget.enabled
                ? () {
                    if (selected != null) return;
                    setState(() => selected = value);
                    widget.onAnswerSelected(value);
                  }
                : null,

            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: color,
              disabledForegroundColor: color == null ? null : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppStyle.buttonRadius),
              ),
            ),

            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
