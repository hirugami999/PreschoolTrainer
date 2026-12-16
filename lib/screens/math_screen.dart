import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/topic_card.dart';
import '../widgets/topic_grid.dart';

import 'count_to_ten/count_to_ten_screen.dart';
import 'count_to_ten/number_composition/number_composition_screen.dart';
import 'crossing_ten/crossing_ten_screen.dart';
import 'multiplication/multiplication_screen.dart';
import 'learning_path_screen.dart';

class MathScreen extends StatelessWidget {
  const MathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Выбери тему',

      child: TopicGrid(
        showMascotPair: true,
        children: [
          // Счёт в пределах 10
          TopicCard(
            title: 'Счёт в пределах 10',
            icon: Icons.looks_one_rounded,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CountToTenScreen(),
                ),
              );
            },
          ),

          // Состав числа
          TopicCard(
            title: 'Состав числа',
            icon: Icons.extension_rounded,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NumberCompositionScreen(),
                ),
              );
            },
          ),
          TopicCard(
            title: 'Переход через десяток',
            icon: Icons.calculate_rounded,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CrossingTenScreen()),
            ),
          ),
          TopicCard(
            title: 'Таблица умножения',
            icon: Icons.close_rounded,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MultiplicationScreen()),
            ),
          ),
          TopicCard(
            title: 'Мой путь',
            icon: Icons.route_rounded,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LearningPathScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
