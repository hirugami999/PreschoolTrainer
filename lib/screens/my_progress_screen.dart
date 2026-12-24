import 'package:flutter/material.dart';

import '../progress/level_catalog.dart';
import '../progress/progress_store.dart';
import '../progress/progress_scope.dart';
import '../widgets/level_progress_tile.dart';
import '../widgets/progress_view.dart';

class MyProgressScreen extends StatelessWidget {
  final ProgressStore? progressStore;

  const MyProgressScreen({super.key, this.progressStore});

  @override
  Widget build(BuildContext context) => ProgressView(
    title: 'Мой прогресс',
    store: progressStore ?? ProgressScope.read(context),
    builder: (context, store) {
      final levels = learningSections.expand((section) => section.levels);
      final results = levels.map((level) => store.forLevel(level.id)).nonNulls;
      final passed = results.where((result) => result.passed).length;
      final stars = results.fold(0, (sum, result) => sum + result.stars);
      return ListView(
        children: [
          Text(
            'Пройдено уровней: $passed / ${levels.length}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text('Всего звёзд: $stars', style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 12),
          Text(
            'Завершено тренировок: ${results.fold(0, (sum, result) => sum + result.attempts)}',
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 24),
          for (final section in learningSections) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                section.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final level in section.levels)
              if (store.forLevel(level.id) != null)
                LevelProgressTile(
                  level: level,
                  progress: store.forLevel(level.id),
                ),
            if (!section.levels.any(
              (level) => store.forLevel(level.id) != null,
            ))
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: Text(
                  'Пока нет результатов',
                  style: TextStyle(fontSize: 18),
                ),
              ),
          ],
        ],
      );
    },
  );
}
