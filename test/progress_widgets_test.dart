import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/progress/level_catalog.dart';
import 'package:preschool_trainer/progress/level_ids.dart';
import 'package:preschool_trainer/progress/progress_scope.dart';
import 'package:preschool_trainer/progress/progress_store.dart';
import 'package:preschool_trainer/screens/count_to_ten/mixed_to_ten_task_screen.dart';
import 'package:preschool_trainer/screens/count_to_ten/number_composition/number_composition_task_screen.dart';
import 'package:preschool_trainer/screens/count_to_ten/plus_one_task_screen.dart';
import 'package:preschool_trainer/screens/count_to_ten/step_task_screen.dart';
import 'package:preschool_trainer/screens/crossing_ten/crossing_ten_examples.dart';
import 'package:preschool_trainer/screens/crossing_ten/crossing_ten_task_screen.dart';
import 'package:preschool_trainer/screens/learning_path_screen.dart';
import 'package:preschool_trainer/screens/my_progress_screen.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_task_screen.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_examples.dart';
import 'package:preschool_trainer/screens/result_screen.dart';
import 'package:preschool_trainer/widgets/exercise_layout.dart';
import 'package:preschool_trainer/widgets/level_progress_tile.dart';

import 'support/memory_progress_storage.dart';

Widget _app(ProgressStore store, Widget home) => ProgressScope(
  store: store,
  child: MaterialApp(home: home),
);

void main() {
  testWidgets(
    'Result saves once across rebuilds and offers failed-write retry',
    (tester) async {
      final storage = MemoryProgressStorage()..failWrite = true;
      final store = ProgressStore(storage);
      Widget result() => _app(
        store,
        ResultScreen(
          levelId: LevelIds.step(1),
          correctAnswers: 19,
          totalTasks: 20,
        ),
      );
      await tester.pumpWidget(result());
      await tester.pumpAndSettle();
      expect(storage.writes, 1);
      expect(find.text('Не удалось сохранить. Повторить'), findsOneWidget);
      storage.failWrite = false;
      await tester.tap(find.text('Не удалось сохранить. Повторить'));
      await tester.pumpAndSettle();
      expect(storage.writes, 2);
      expect(store.forLevel(LevelIds.step(1))!.attempts, 1);
      await tester.pumpWidget(result());
      await tester.pumpAndSettle();
      expect(storage.writes, 2);
      expect(store.forLevel(LevelIds.step(1))!.stars, 3);
    },
  );

  final exercises = <String, Widget>{
    LevelIds.step(2): const StepTaskScreen(step: 2, title: '+2'),
    LevelIds.step(1): const PlusOneTaskScreen(),
    LevelIds.mixedToTen: const MixedToTenTaskScreen(),
    LevelIds.composition(4, false): const NumberCompositionTaskScreen(
      number: 4,
      isMissingNumber: false,
    ),
    LevelIds.composition(4, true): const NumberCompositionTaskScreen(
      number: 4,
      isMissingNumber: true,
    ),
    LevelIds.crossing('mixed'): const CrossingTenTaskScreen(
      mode: CrossingTenMode.mixed,
    ),
    LevelIds.multiplication(10): const MultiplicationTaskScreen(factor: 10),
    LevelIds.division(10): const MultiplicationTaskScreen(
      factor: 10,
      mode: TableMode.division,
    ),
    LevelIds.multiplicationDivisionMixed: const MultiplicationTaskScreen(
      mode: TableMode.mixed,
    ),
  };
  for (final entry in exercises.entries) {
    testWidgets(
      '${entry.key} saves only a completed training under its catalog ID',
      (tester) async {
        final storage = MemoryProgressStorage();
        final store = ProgressStore(storage);
        await tester.pumpWidget(_app(store, entry.value));
        var layout = tester.widget<ExerciseLayout>(find.byType(ExerciseLayout));
        final total = layout.totalTasks;
        for (var task = 1; task <= total; task++) {
          layout = tester.widget<ExerciseLayout>(find.byType(ExerciseLayout));
          expect(storage.writes, 0);
          layout.onAnswerSelected(
            layout.answerValues?.first ?? layout.minValue,
          );
          await tester.pump(const Duration(milliseconds: 1200));
          await tester.pumpAndSettle();
        }
        expect(find.byType(ResultScreen), findsOneWidget);
        final result = tester.widget<ResultScreen>(find.byType(ResultScreen));
        expect(result.levelId, entry.key);
        expect(storage.writes, 1);
        expect(store.forLevel(entry.key)!.correct, result.correctAnswers);
        expect(store.forLevel(entry.key)!.total, total);
      },
    );
  }

  testWidgets('Leaving an unfinished training saves no result', (tester) async {
    final storage = MemoryProgressStorage();
    final store = ProgressStore(storage);
    await tester.pumpWidget(
      _app(
        store,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MultiplicationTaskScreen(factor: 2),
                ),
              ),
              child: const Text('Начать'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    final layout = tester.widget<ExerciseLayout>(find.byType(ExerciseLayout));
    layout.onAnswerSelected(layout.answerValues!.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1150));
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(ResultScreen), findsNothing);
    expect(storage.writes, 0);
    expect(store.forLevel(LevelIds.multiplication(2)), isNull);
  });

  testWidgets('Path recommends the next level and keeps every level playable', (
    tester,
  ) async {
    final store = ProgressStore(MemoryProgressStorage());
    await store.record(LevelIds.step(1), 12, 20);
    await tester.pumpWidget(_app(store, const LearningPathScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дошкола'));
    await tester.pumpAndSettle();
    final first = tester.widget<LevelProgressTile>(
      find.byKey(ValueKey(LevelIds.step(1))),
    );
    final next = tester.widget<LevelProgressTile>(
      find.byKey(ValueKey(LevelIds.step(-1))),
    );
    expect(first.recommended, isFalse);
    expect(first.progress!.passed, isTrue);
    expect(next.recommended, isTrue);
    expect(first.onTap, isNotNull);
    expect(next.onTap, isNotNull);
    await tester.ensureVisible(find.byKey(ValueKey(LevelIds.step(1))));
    await tester.tap(find.byKey(ValueKey(LevelIds.step(1))));
    await tester.pumpAndSettle();
    expect(find.byType(StepTaskScreen), findsOneWidget);
  });

  testWidgets(
    'Summary totals best stars and passed levels without counting retries twice',
    (tester) async {
      final store = ProgressStore(MemoryProgressStorage());
      await store.record(LevelIds.step(1), 12, 20);
      await store.record(LevelIds.step(1), 0, 20);
      await store.record(LevelIds.multiplication(2), 19, 20);
      await store.record(LevelIds.crossing('mixed'), 1, 20);
      await tester.pumpWidget(_app(store, const MyProgressScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Пройдено уровней: 2 / 65'), findsOneWidget);
      expect(find.text('Всего звёзд: 4'), findsOneWidget);
      expect(find.text('Лучший результат: 12 / 20 (60%)'), findsOneWidget);
    },
  );

  for (final size in [const Size(320, 568), const Size(568, 320)]) {
    testWidgets('Path and progress fit $size with large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = ProgressStore(MemoryProgressStorage());
      for (final section in learningSections) {
        await store.record(section.levels.first.id, 19, 20);
      }
      for (final screen in [
        const LearningPathScreen(),
        const MyProgressScreen(),
      ]) {
        await tester.pumpWidget(
          _app(
            store,
            MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(1.6),
              ),
              child: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (screen is LearningPathScreen) {
          await tester.tap(find.text('Дошкола'));
          await tester.pumpAndSettle();
        }
        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
