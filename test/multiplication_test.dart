import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/screens/math_screen.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_examples.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_screen.dart';
import 'package:preschool_trainer/screens/multiplication/multiplication_task_screen.dart';
import 'package:preschool_trainer/screens/result_screen.dart';
import 'package:preschool_trainer/widgets/answer_options.dart';
import 'package:preschool_trainer/widgets/exercise_layout.dart';

void main() {
  for (final factor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null]) {
    test(
      'Table $factor has valid products, options and varied expressions',
      () {
        for (var seed = 0; seed < 100; seed++) {
          final random = Random(seed);
          final examples = generateMultiplicationExamples(
            random,
            factor: factor,
          );
          expect(examples, hasLength(20));
          String? previous;
          for (final example in examples) {
            expect(example.left, inInclusiveRange(2, 10));
            expect(example.right, inInclusiveRange(factor == null ? 2 : 1, 10));
            if (factor != null) expect(example.left, factor);
            expect(example.answer, example.left * example.right);
            expect(example.answer, inInclusiveRange(2, 100));
            expect(example.expression, isNot(previous));
            previous = example.expression;
            final answers = generateMultiplicationAnswers(example, random);
            expect(answers, hasLength(4));
            expect(answers.toSet(), hasLength(4));
            expect(answers, contains(example.answer));
            expect(answers, everyElement(inInclusiveRange(0, 100)));
            for (final answer in answers) {
              expect((answer - example.answer).abs(), lessThanOrEqualTo(10));
            }
          }
          if (factor == null) {
            expect(
              examples.map((example) => example.expression).toSet(),
              hasLength(20),
            );
            expect(
              examples.map((example) => example.left).toSet().length,
              greaterThan(1),
            );
          } else {
            for (var start = 0; start < 20; start += 10) {
              expect(
                examples
                    .skip(start)
                    .take(10)
                    .map((example) => example.right)
                    .toSet(),
                containsAll(List.generate(10, (index) => index + 1)),
              );
            }
          }
        }
      },
    );

    testWidgets('Table $factor checks answers and finishes exactly 20 tasks', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: MultiplicationTaskScreen(factor: factor)),
      );
      for (var task = 1; task <= 20; task++) {
        final layout = tester.widget<ExerciseLayout>(
          find.byType(ExerciseLayout),
        );
        expect(layout.currentTask, task);
        final parts = layout.example.split(' ');
        final answer = int.parse(parts[0]) * int.parse(parts[2]);
        final options = tester.widget<AnswerOptions>(
          find.byType(AnswerOptions),
        );
        expect(options.values, hasLength(4));
        expect(
          find.descendant(
            of: find.byType(AnswerOptions),
            matching: find.byType(ElevatedButton),
          ),
          findsNWidgets(4),
        );
        final selected = task == 1
            ? options.values!.firstWhere((value) => value != answer)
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
          tester.widget<ExerciseLayout>(find.byType(ExerciseLayout)).example,
          '${parts[0]} × ${parts[2]} = $answer',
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

  test('Invalid table factors are rejected', () {
    for (final factor in [-1, 0, 1, 11, 100]) {
      expect(
        () => generateMultiplicationExamples(Random(0), factor: factor),
        throwsRangeError,
      );
    }
  });

  test('Answer placement and task order vary with the seed', () {
    final positions = <int>{};
    final sequences = <String>{};
    for (var seed = 0; seed < 30; seed++) {
      final random = Random(seed);
      sequences.add(
        generateMultiplicationExamples(
          random,
          factor: 10,
        ).map((example) => example.expression).join(','),
      );
      const example = MultiplicationExample(10, 10);
      positions.add(
        generateMultiplicationAnswers(example, random).indexOf(100),
      );
    }
    expect(positions, hasLength(4));
    expect(sequences.length, greaterThan(1));
  });

  testWidgets('Math opens the multiplication menu and each mode', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MathScreen()));
    final topic = find.text('Таблица умножения');
    await tester.scrollUntilVisible(topic, 300);
    await tester.tap(topic);
    await tester.pumpAndSettle();
    expect(find.byType(MultiplicationScreen), findsOneWidget);
    await tester.tap(find.text('Умножение'));
    await tester.pumpAndSettle();
    for (final factor in [2, 3, 4, 5, 6, 7, 8, 9, 10, null]) {
      final label = find.text(
        factor == null ? 'Смешанные примеры' : '×$factor',
      );
      await tester.scrollUntilVisible(label, 200);
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<MultiplicationTaskScreen>(
              find.byType(MultiplicationTaskScreen),
            )
            .factor,
        factor,
      );
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
    }
  });
}
