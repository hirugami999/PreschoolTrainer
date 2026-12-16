import 'package:flutter/widgets.dart';

import '../screens/count_to_ten/mixed_to_ten_task_screen.dart';
import '../screens/count_to_ten/number_composition/number_composition_task_screen.dart';
import '../screens/count_to_ten/step_task_screen.dart';
import '../screens/crossing_ten/crossing_ten_examples.dart';
import '../screens/crossing_ten/crossing_ten_task_screen.dart';
import '../screens/multiplication/multiplication_task_screen.dart';
import '../screens/multiplication/multiplication_examples.dart';
import 'level_ids.dart';

class LearningLevel {
  final String id;
  final String title;
  final WidgetBuilder build;

  const LearningLevel(this.id, this.title, this.build);
}

class LearningSection {
  final String title;
  final List<LearningLevel> levels;

  const LearningSection(this.title, this.levels);
}

final learningSections = <LearningSection>[
  LearningSection('Дошкола', [
    for (var amount = 1; amount <= 9; amount++)
      for (final step in [amount, -amount])
        LearningLevel(
          LevelIds.step(step),
          '${step > 0 ? '+' : '−'}${step.abs()} в пределах 10',
          (_) => StepTaskScreen(
            step: step,
            title: '${step > 0 ? '+' : '−'}${step.abs()}',
          ),
        ),
    LearningLevel(
      LevelIds.mixedToTen,
      '+1 и −1',
      (_) => const MixedToTenTaskScreen(),
    ),
    for (var number = 3; number <= 10; number++)
      for (final missing in [false, true])
        LearningLevel(
          LevelIds.composition(number, missing),
          'Состав $number — ${missing ? 'Число пропало' : 'Примеры'}',
          (_) => NumberCompositionTaskScreen(
            number: number,
            isMissingNumber: missing,
          ),
        ),
  ]),
  LearningSection('Переход через десяток', [
    for (final mode in CrossingTenMode.values)
      LearningLevel(
        LevelIds.crossing(mode.name),
        mode.title,
        (_) => CrossingTenTaskScreen(mode: mode),
      ),
  ]),
  LearningSection('Таблица умножения', [
    for (final factor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null])
      LearningLevel(
        LevelIds.multiplication(factor),
        factor == null ? 'Смешанные примеры' : '×$factor',
        (_) => MultiplicationTaskScreen(factor: factor),
      ),
    for (final divisor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null])
      LearningLevel(
        LevelIds.division(divisor),
        divisor == null ? 'Смешанное деление' : '÷$divisor',
        (_) =>
            MultiplicationTaskScreen(factor: divisor, mode: TableMode.division),
      ),
    LearningLevel(
      LevelIds.multiplicationDivisionMixed,
      'Умножение и деление',
      (_) => const MultiplicationTaskScreen(mode: TableMode.mixed),
    ),
  ]),
];
