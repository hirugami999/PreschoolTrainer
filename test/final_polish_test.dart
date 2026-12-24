import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/progress/level_ids.dart';
import 'package:preschool_trainer/progress/progress_scope.dart';
import 'package:preschool_trainer/progress/progress_store.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_examples.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_task_screen.dart';
import 'package:preschool_trainer/screens/result_screen.dart';
import 'package:preschool_trainer/widgets/answer_options.dart';
import 'package:preschool_trainer/widgets/app_style.dart';
import 'package:preschool_trainer/widgets/exercise_layout.dart';

import 'support/memory_progress_storage.dart';

void main() {
  testWidgets('Review repeats only mistakes and never saves or awards stars', (
    tester,
  ) async {
    final storage = MemoryProgressStorage();
    final store = ProgressStore(storage);
    await tester.pumpWidget(
      ProgressScope(
        store: store,
        child: const MaterialApp(
          home: MultiplicationTaskScreen(mode: TableMode.mixed),
        ),
      ),
    );
    final mistakes = <String>[];
    for (var index = 0; index < 20; index++) {
      final layout = tester.widget<ExerciseLayout>(find.byType(ExerciseLayout));
      final answer = layout.correctValue!;
      if (index < 3) mistakes.add(layout.example);
      layout.onAnswerSelected(index < 3 ? -1 : answer);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
    }
    expect(storage.writes, 1);
    expect(find.text('85% правильных ответов'), findsOneWidget);
    await tester.ensureVisible(find.text('Повторить ошибки'));
    await tester.tap(find.text('Повторить ошибки'));
    await tester.pumpAndSettle();
    for (var index = 0; index < 3; index++) {
      final layout = tester.widget<ExerciseLayout>(find.byType(ExerciseLayout));
      expect(layout.totalTasks, 3);
      expect(layout.example, mistakes[index]);
      layout.onAnswerSelected(layout.correctValue!);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Разбор ошибок завершён'), findsOneWidget);
    expect(find.text('Повторить ошибки'), findsNothing);
    expect(find.text('★★★'), findsNothing);
    expect(storage.writes, 1);
    expect(store.forLevel(LevelIds.multiplicationDivisionMixed)!.correct, 17);
    expect(store.forLevel(LevelIds.multiplicationDivisionMixed)!.attempts, 1);
  });

  testWidgets('Result shows percentage, best score and starts a fresh retry', (
    tester,
  ) async {
    final storage = MemoryProgressStorage();
    final store = ProgressStore(storage);
    final id = LevelIds.division(4);
    await store.record(id, 19, 20);
    Widget app() => ProgressScope(
      store: store,
      child: MaterialApp(
        home: ResultScreen(levelId: id, correctAnswers: 17, totalTasks: 20),
      ),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('85% правильных ответов'), findsOneWidget);
    expect(find.text('Лучший результат: 19 / 20 (95%)'), findsOneWidget);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(storage.writes, 2);
    await tester.ensureVisible(find.text('Повторить'));
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    final screen = tester.widget<MultiplicationTaskScreen>(
      find.byType(MultiplicationTaskScreen),
    );
    expect(screen.mode, TableMode.division);
    expect(screen.factor, 4);
    expect(
      tester.widget<ExerciseLayout>(find.byType(ExerciseLayout)).currentTask,
      1,
    );
    expect(storage.writes, 2);
  });

  testWidgets(
    'Answer buttons mark correct and selected wrong values and block repeats',
    (tester) async {
      var enabled = true;
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, update) => Scaffold(
              body: AnswerOptions(
                minValue: 0,
                maxValue: 10,
                values: const [3, 4, 5, 6],
                correctValue: 5,
                enabled: enabled,
                onAnswerSelected: (_) {
                  calls++;
                  update(() => enabled = false);
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      final wrong = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, '4'),
      );
      final correct = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, '5'),
      );
      expect(
        wrong.style!.backgroundColor!.resolve({WidgetState.disabled}),
        AppStyle.error,
      );
      expect(
        correct.style!.backgroundColor!.resolve({WidgetState.disabled}),
        AppStyle.success,
      );
      await tester.tap(find.text('5'));
      expect(calls, 1);
    },
  );
}
