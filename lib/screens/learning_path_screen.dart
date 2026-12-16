import 'package:flutter/material.dart';

import '../progress/level_catalog.dart';
import '../progress/progress_store.dart';
import '../progress/progress_scope.dart';
import '../widgets/app_style.dart';
import '../widgets/level_progress_tile.dart';
import '../widgets/progress_view.dart';
import 'my_progress_screen.dart';

class LearningPathScreen extends StatelessWidget {
  final ProgressStore? progressStore;

  const LearningPathScreen({super.key, this.progressStore});

  @override
  Widget build(BuildContext context) => ProgressView(
    title: 'Мой путь',
    store: progressStore ?? ProgressScope.read(context),
    builder: (context, store) => ListView(
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.star_rounded, color: AppStyle.yellow),
          label: const Text('Мой прогресс'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MyProgressScreen(progressStore: store),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final section in learningSections)
          _section(context, section, store),
      ],
    ),
  );

  Widget _section(
    BuildContext context,
    LearningSection section,
    ProgressStore store,
  ) {
    final next = section.levels
        .where((level) => !(store.forLevel(level.id)?.passed ?? false))
        .firstOrNull;
    return ExpansionTile(
      textColor: Colors.white,
      collapsedTextColor: Colors.white,
      iconColor: AppStyle.yellow,
      collapsedIconColor: AppStyle.yellow,
      tilePadding: const EdgeInsets.symmetric(vertical: 8),
      title: Text(
        section.title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      children: [
        for (final level in section.levels)
          LevelProgressTile(
            key: ValueKey(level.id),
            level: level,
            progress: store.forLevel(level.id),
            recommended: next?.id == level.id,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: level.build),
            ),
          ),
      ],
    );
  }
}
