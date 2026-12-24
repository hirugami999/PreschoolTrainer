import 'dart:math';

import 'package:flutter/material.dart';

import '../../widgets/exercise_layout.dart';
import '../result_screen.dart';
import '../../progress/level_ids.dart';
import 'multiplication_examples.dart';

class MultiplicationTaskScreen extends StatefulWidget {
  final int? factor;
  final TableMode mode;
  final List<MultiplicationExample>? reviewExamples;

  const MultiplicationTaskScreen({
    super.key,
    this.factor,
    this.mode = TableMode.multiplication,
    this.reviewExamples,
  });

  @override
  State<MultiplicationTaskScreen> createState() =>
      _MultiplicationTaskScreenState();
}

class _MultiplicationTaskScreenState extends State<MultiplicationTaskScreen> {
  final random = Random();
  late final examples =
      widget.reviewExamples ??
      switch (widget.mode) {
        TableMode.multiplication => generateMultiplicationExamples(
          random,
          factor: widget.factor,
        ),
        TableMode.division => generateDivisionExamples(
          random,
          divisor: widget.factor,
        ),
        TableMode.mixed => generateMixedTableExamples(random),
      };
  String get levelId => switch (widget.mode) {
    TableMode.multiplication => LevelIds.multiplication(widget.factor),
    TableMode.division => LevelIds.division(widget.factor),
    TableMode.mixed => LevelIds.multiplicationDivisionMixed,
  };
  late List<int> answers = generateMultiplicationAnswers(
    examples.first,
    random,
  );
  int taskIndex = 0;
  int correctAnswers = 0;
  bool? feedbackIsCorrect;
  final mistakes = <MultiplicationExample>[];

  void selectAnswer(int answer) {
    if (feedbackIsCorrect != null) return;
    setState(() {
      feedbackIsCorrect = answer == examples[taskIndex].answer;
      if (feedbackIsCorrect!) correctAnswers++;
      if (!feedbackIsCorrect!) mistakes.add(examples[taskIndex]);
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (taskIndex + 1 == examples.length) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              levelId: widget.reviewExamples == null ? levelId : null,
              isReview: widget.reviewExamples != null,
              reviewBuilder: mistakes.isEmpty
                  ? null
                  : (_) => MultiplicationTaskScreen(
                      mode: widget.mode,
                      factor: widget.factor,
                      reviewExamples: List.unmodifiable(mistakes),
                    ),
              correctAnswers: correctAnswers,
              totalTasks: examples.length,
            ),
          ),
        );
      } else {
        setState(() {
          taskIndex++;
          answers = generateMultiplicationAnswers(examples[taskIndex], random);
          feedbackIsCorrect = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final example = examples[taskIndex];
    final answered = feedbackIsCorrect != null;
    return ExerciseLayout(
      correctValue: example.answer,
      title: widget.reviewExamples != null
          ? 'Повторим ошибки'
          : switch (widget.mode) {
              TableMode.multiplication =>
                widget.factor == null
                    ? 'Смешанные примеры'
                    : 'Таблица ×${widget.factor}',
              TableMode.division =>
                widget.factor == null
                    ? 'Смешанное деление'
                    : 'Таблица ÷${widget.factor}',
              TableMode.mixed => 'Умножение и деление',
            },
      example: '${example.expression} = ${answered ? example.answer : '?'}',
      currentTask: taskIndex + 1,
      totalTasks: examples.length,
      minValue: 0,
      maxValue: widget.mode == TableMode.division ? 10 : 100,
      answerValues: answers,
      enabled: !answered,
      feedbackIsCorrect: feedbackIsCorrect,
      feedbackMessage: answered
          ? (feedbackIsCorrect! ? 'Верно!' : 'Неверно')
          : '',
      onAnswerSelected: selectAnswer,
    );
  }
}
