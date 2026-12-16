import 'package:flutter/material.dart';

import '../../widgets/app_scaffold.dart';
import '../../widgets/topic_card.dart';
import '../../widgets/topic_grid.dart';
import 'crossing_ten_examples.dart';
import 'crossing_ten_task_screen.dart';

class CrossingTenScreen extends StatelessWidget {
  const CrossingTenScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Переход через десяток',
    child: TopicGrid(
      children: [
        for (final mode in CrossingTenMode.values)
          TopicCard(
            title: mode.title,
            icon: Icons.calculate_rounded,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CrossingTenTaskScreen(mode: mode),
              ),
            ),
          ),
      ],
    ),
  );
}
