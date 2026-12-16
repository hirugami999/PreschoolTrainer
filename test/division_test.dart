import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_examples.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_screen.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_task_screen.dart';
import 'package:preschool_trainer/screens/result_screen.dart';
import 'package:preschool_trainer/widgets/answer_options.dart';
import 'package:preschool_trainer/widgets/exercise_layout.dart';

void main() {
  for (final divisor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null]) {
    test('Division $divisor is exact, varied and has four unique answers', () {
      for (var seed = 0; seed < 100; seed++) {
        final random = Random(seed);
        final examples = generateDivisionExamples(random, divisor: divisor);
        expect(examples, hasLength(20));
        _checkSeries(examples, random);
        expect(examples.every((example) => example.isDivision), isTrue);
        if (divisor == null) {
          expect(
            examples.map((example) => example.expression).toSet(),
            hasLength(20),
          );
        } else {
          for (var start = 0; start < 20; start += 10) {
            expect(
              examples
                  .skip(start)
                  .take(10)
                  .map((example) => example.answer)
                  .toSet(),
              containsAll(List.generate(10, (index) => index + 1)),
            );
          }
          expect(examples.every((example) => example.right == divisor), isTrue);
        }
      }
    });
  }

  test(
    'Mixed series contains exactly ten of each operation without duplicates',
    () {
      final orders = <String>{};
      for (var seed = 0; seed < 100; seed++) {
        final random = Random(seed);
        final examples = generateMixedTableExamples(random);
        expect(examples, hasLength(20));
        expect(examples.where((example) => example.isDivision), hasLength(10));
        expect(examples.where((example) => !example.isDivision), hasLength(10));
        expect(
          examples.map((example) => example.expression).toSet(),
          hasLength(20),
        );
        _checkSeries(examples, random);
        orders.add(
          examples.map((example) => example.isDivision ? '÷' : '×').join(),
        );
      }
      expect(orders.length, greaterThan(1));
    },
  );

  test('Zero and out-of-range divisors are rejected', () {
    for (final divisor in [-10, -1, 0, 1, 11, 100]) {
      expect(
        () => generateDivisionExamples(Random(0), divisor: divisor),
        throwsRangeError,
      );
    }
  });

  for (final mode in [TableMode.division, TableMode.mixed]) {
    testWidgets('$mode keeps feedback, four buttons, timing and final score', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: MultiplicationTaskScreen(mode: mode)),
      );
      for (var task = 1; task <= 20; task++) {
        final layout = tester.widget<ExerciseLayout>(
          find.byType(ExerciseLayout),
        );
        expect(layout.currentTask, task);
        final parts = layout.example.split(' ');
        final left = int.parse(parts[0]);
        final right = int.parse(parts[2]);
        final answer = parts[1] == '÷' ? left ~/ right : left * right;
        final values = tester
            .widget<AnswerOptions>(find.byType(AnswerOptions))
            .values!;
        expect(values, hasLength(4));
        expect(values.toSet(), hasLength(4));
        expect(values, contains(answer));
        final selected = task == 1
            ? values.firstWhere((value) => value != answer)
            : answer;
        final button = find.descendant(
          of: find.byType(AnswerOptions),
          matching: find.text('$selected'),
        );
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        layout.onAnswerSelected(answer);
        await tester.pump();
        expect(find.text(task == 1 ? 'Неверно' : 'Верно!'), findsOneWidget);
        expect(
          find.byIcon(
            task == 1 ? Icons.cancel_rounded : Icons.check_circle_rounded,
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<AnswerOptions>(find.byType(AnswerOptions)).enabled,
          isFalse,
        );
        await tester.pump(const Duration(milliseconds: 1199));
        expect(
          tester
              .widget<ExerciseLayout>(find.byType(ExerciseLayout))
              .currentTask,
          task,
        );
        expect(find.byType(ResultScreen), findsNothing);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
      }
      expect(find.text('19 / 20'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('All division tables and mixed operations are reachable', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MultiplicationScreen()));
    expect(find.text('Умножение'), findsOneWidget);
    expect(find.text('Деление'), findsOneWidget);
    await tester.tap(find.text('Деление'));
    await tester.pumpAndSettle();
    for (final divisor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null]) {
      final label = find.text(
        divisor == null ? 'Смешанное деление' : '÷$divisor',
      );
      await tester.scrollUntilVisible(label, 250);
      await tester.tap(label);
      await tester.pumpAndSettle();
      final screen = tester.widget<MultiplicationTaskScreen>(
        find.byType(MultiplicationTaskScreen),
      );
      expect(screen.mode, TableMode.division);
      expect(screen.factor, divisor);
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Умножение и деление'), 250);
    await tester.tap(find.text('Умножение и деление'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<MultiplicationTaskScreen>(
            find.byType(MultiplicationTaskScreen),
          )
          .mode,
      TableMode.mixed,
    );
  });
}

void _checkSeries(List<MultiplicationExample> examples, Random random) {
  String? previous;
  for (final example in examples) {
    expect(example.expression, isNot(previous));
    previous = example.expression;
    if (example.isDivision) {
      expect(example.right, inInclusiveRange(2, 10));
      expect(example.left, inInclusiveRange(2, 100));
      expect(example.left % example.right, 0);
      expect(example.answer, inInclusiveRange(1, 10));
      expect(example.left, example.right * example.answer);
    } else {
      expect(example.left, inInclusiveRange(2, 10));
      expect(example.right, inInclusiveRange(2, 10));
      expect(example.answer, example.left * example.right);
    }
    final answers = generateMultiplicationAnswers(example, random);
    expect(answers, hasLength(4));
    expect(answers.toSet(), hasLength(4));
    expect(answers.where((value) => value == example.answer), hasLength(1));
    expect(
      answers,
      everyElement(inInclusiveRange(0, example.isDivision ? 10 : 100)),
    );
  }
}
