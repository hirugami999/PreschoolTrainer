import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/screens/crossing_ten/crossing_ten_examples.dart';
import 'package:preschool_trainer/screens/crossing_ten/crossing_ten_screen.dart';
import 'package:preschool_trainer/screens/crossing_ten/crossing_ten_task_screen.dart';
import 'package:preschool_trainer/screens/math_screen.dart';
import 'package:preschool_trainer/screens/result_screen.dart';
import 'package:preschool_trainer/widgets/answer_options.dart';
import 'package:preschool_trainer/widgets/exercise_layout.dart';

void main() {
  for (final mode in CrossingTenMode.values) {
    test('${mode.title} has valid varied crossing expressions', () {
      for (var seed = 0; seed < 100; seed++) {
        final examples = generateCrossingTenExamples(mode, Random(seed));
        expect(examples, hasLength(20));
        final seen = <String>{};
        String? previous;
        for (final example in examples) {
          expect(example.expression, isNot(previous));
          previous = example.expression;
          seen.add(example.expression);
          expect(example.right, inInclusiveRange(2, 9));
          if (example.isAddition) {
            expect(example.left, inInclusiveRange(2, 9));
            expect(example.answer, example.left + example.right);
            expect(example.answer, inInclusiveRange(11, 18));
          } else {
            expect(example.left, inInclusiveRange(11, 18));
            expect(example.answer, example.left - example.right);
            expect(example.answer, inInclusiveRange(2, 9));
          }
          if (mode.step != null) {
            expect(example.right, mode.step!.abs());
            expect(example.isAddition, mode.step! > 0);
          }
        }
        if (mode == CrossingTenMode.addition) {
          expect(examples.every((example) => example.isAddition), isTrue);
        }
        if (mode == CrossingTenMode.subtraction) {
          expect(examples.every((example) => !example.isAddition), isTrue);
        }
        if (mode == CrossingTenMode.mixed) {
          expect(
            examples.where((example) => example.isAddition),
            hasLength(10),
          );
        }
        expect(seen.length, mode.step == null ? 20 : mode.step!.abs() - 1);
      }
      expect(
        generateCrossingTenExamples(
          mode,
          Random(1),
        ).map((example) => example.expression).toList(),
        isNot(
          generateCrossingTenExamples(
            mode,
            Random(2),
          ).map((example) => example.expression).toList(),
        ),
      );
    });

    testWidgets('${mode.title} completes 20 tasks with existing feedback', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: CrossingTenTaskScreen(mode: mode)),
      );
      for (var task = 1; task <= 20; task++) {
        final layout = tester.widget<ExerciseLayout>(
          find.byType(ExerciseLayout),
        );
        expect(layout.currentTask, task);
        final parts = layout.example.split(' ');
        final left = int.parse(parts[0]);
        final right = int.parse(parts[2]);
        final answer = parts[1] == '+' ? left + right : left - right;
        final options = tester.widget<AnswerOptions>(
          find.byType(AnswerOptions),
        );
        expect(answer, inInclusiveRange(options.minValue, options.maxValue));
        final button = find.descendant(
          of: find.byType(AnswerOptions),
          matching: find.text('$answer'),
        );
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        // A second call through the same handler must not count twice.
        layout.onAnswerSelected(answer);
        await tester.pump();
        expect(find.text('Верно!'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1199));
        expect(find.byType(ResultScreen), findsNothing);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
      }
      expect(find.text('20 / 20'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Topic opens the new menu and selected training', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MathScreen()));
    final topic = find.text('Переход через десяток');
    await tester.scrollUntilVisible(topic, 300);
    await tester.tap(topic);
    await tester.pumpAndSettle();
    expect(find.byType(CrossingTenScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('−9'), 300);
    await tester.tap(find.text('−9'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CrossingTenTaskScreen>(find.byType(CrossingTenTaskScreen))
          .mode,
      CrossingTenMode.minusNine,
    );
  });
}
