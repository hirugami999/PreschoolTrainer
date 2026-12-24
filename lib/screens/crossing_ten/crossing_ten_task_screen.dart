import 'dart:math';

import 'package:flutter/material.dart';

import '../../widgets/exercise_layout.dart';
import '../result_screen.dart';
import '../../progress/level_ids.dart';
import 'crossing_ten_examples.dart';

class CrossingTenTaskScreen extends StatefulWidget {
  final CrossingTenMode mode;

  const CrossingTenTaskScreen({super.key, required this.mode});

  @override
  State<CrossingTenTaskScreen> createState() => _CrossingTenTaskScreenState();
}

class _CrossingTenTaskScreenState extends State<CrossingTenTaskScreen> {
  late final examples = generateCrossingTenExamples(widget.mode, Random());
  int taskIndex = 0;
  int correctAnswers = 0;
  bool? feedbackIsCorrect;

  void selectAnswer(int answer) {
    if (feedbackIsCorrect != null) return;
    setState(() {
      feedbackIsCorrect = answer == examples[taskIndex].answer;
      if (feedbackIsCorrect!) correctAnswers++;
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (taskIndex + 1 == examples.length) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              levelId: LevelIds.crossing(widget.mode.name),
              correctAnswers: correctAnswers,
              totalTasks: examples.length,
            ),
          ),
        );
      } else {
        setState(() {
          taskIndex++;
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
      title: widget.mode.title,
      example: '${example.expression} = ${answered ? example.answer : '?'}',
      currentTask: taskIndex + 1,
      totalTasks: examples.length,
      feedbackIsCorrect: feedbackIsCorrect,
      feedbackMessage: answered
          ? (feedbackIsCorrect! ? 'Верно!' : 'Неверно')
          : '',
      minValue: 0,
      maxValue: 20,
      enabled: !answered,
      onAnswerSelected: selectAnswer,
    );
  }
}
