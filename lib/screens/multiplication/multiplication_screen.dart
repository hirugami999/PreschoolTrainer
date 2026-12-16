import 'package:flutter/material.dart';

import '../../widgets/app_scaffold.dart';
import '../../widgets/topic_card.dart';
import '../../widgets/topic_grid.dart';
import 'multiplication_task_screen.dart';
import 'multiplication_examples.dart';

class MultiplicationScreen extends StatelessWidget {
  final TableMode? mode;
  const MultiplicationScreen({super.key, this.mode});

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: mode == TableMode.division ? 'Деление' : 'Таблица умножения',
    child: TopicGrid(
      children: [
        if (mode == null)
          for (final selected in TableMode.values)
            TopicCard(
              title: switch (selected) {
                TableMode.multiplication => 'Умножение',
                TableMode.division => 'Деление',
                TableMode.mixed => 'Умножение и деление',
              },
              icon: Icons.calculate_rounded,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => selected == TableMode.mixed
                      ? const MultiplicationTaskScreen(mode: TableMode.mixed)
                      : MultiplicationScreen(mode: selected),
                ),
              ),
            )
        else
          for (final factor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null])
            TopicCard(
              title: mode == TableMode.division
                  ? (factor == null ? 'Смешанное деление' : '÷$factor')
                  : (factor == null ? 'Смешанные примеры' : '×$factor'),
              icon: mode == TableMode.division
                  ? Icons.calculate_rounded
                  : Icons.close_rounded,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MultiplicationTaskScreen(factor: factor, mode: mode!),
                ),
              ),
            ),
      ],
    ),
  );
}
