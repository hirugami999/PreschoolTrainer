import 'package:flutter/material.dart';

import '../progress/level_catalog.dart';
import '../progress/progress_store.dart';
import 'app_style.dart';

class LevelProgressTile extends StatelessWidget {
  final LearningLevel level;
  final LevelProgress? progress;
  final bool recommended;
  final VoidCallback? onTap;

  const LevelProgressTile({
    super.key,
    required this.level,
    this.progress,
    this.recommended = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final result = progress;
    final stars = result?.stars ?? 0;
    final status = result == null
        ? 'Новый'
        : result.passed
        ? 'Пройден'
        : 'Повторим';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppStyle.blue,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: recommended
                  ? Border.all(color: AppStyle.yellow, width: 2)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  level.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(status, style: const TextStyle(fontSize: 18)),
                    Text(
                      '${'★' * stars}${'☆' * (3 - stars)}',
                      semanticsLabel: 'Звёзд: $stars из 3',
                      style: const TextStyle(
                        color: AppStyle.yellow,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
                if (result != null)
                  Text(
                    'Лучший результат: ${result.correct} / ${result.total} (${result.percent}%)',
                    style: const TextStyle(fontSize: 18),
                  ),
                if (recommended)
                  const Text(
                    'Рекомендуем',
                    style: TextStyle(color: AppStyle.yellow, fontSize: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
