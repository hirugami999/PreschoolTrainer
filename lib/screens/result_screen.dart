import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/app_style.dart';
import '../widgets/corner_mascot.dart';
import '../progress/progress_store.dart';
import '../progress/progress_scope.dart';
import 'learning_path_screen.dart';
import '../progress/level_catalog.dart';
import '../widgets/soft_entrance.dart';

class ResultScreen extends StatefulWidget {
  final int correctAnswers, totalTasks;
  final String? levelId;
  final ProgressStore? progressStore;
  final WidgetBuilder? reviewBuilder;
  final bool isReview;
  const ResultScreen({
    super.key,
    required this.correctAnswers,
    required this.totalTasks,
    this.levelId,
    this.progressStore,
    this.reviewBuilder,
    this.isReview = false,
  });
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saveFailed = false;
  bool _saving = false;
  bool _saved = false;
  bool _navigating = false;
  LevelProgress? _best;

  LearningLevel? get _level => learningSections
      .expand((section) => section.levels)
      .where((level) => level.id == widget.levelId)
      .firstOrNull;

  void _open(WidgetBuilder builder) {
    if (_navigating) return;
    _navigating = true;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: builder));
  }

  @override
  void initState() {
    super.initState();
    if (widget.levelId != null && !widget.isReview) _saveProgress();
  }

  Future<void> _saveProgress() async {
    if (_saving || _saved) return;
    _saving = true;
    try {
      final store = widget.progressStore ?? ProgressScope.read(context);
      await store.record(
        widget.levelId!,
        widget.correctAnswers,
        widget.totalTasks,
      );
      _saved = true;
      if (mounted) {
        setState(() {
          _saveFailed = false;
          _best = store.forLevel(widget.levelId!);
        });
      }
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      _saving = false;
    }
  }

  int get correctAnswers => widget.correctAnswers;
  int get totalTasks => widget.totalTasks;

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Готово!',
    child: Center(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SoftEntrance(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppStyle.navy,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const starSize = 100.0;
                        final mascotSize = math.min(
                          72.0,
                          (constraints.maxWidth - starSize) / 2 - 8,
                        );
                        return SizedBox(
                          width: double.infinity,
                          height: starSize,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppStyle.yellow,
                                size: starSize,
                              ),
                              if (mascotSize >= 44)
                                CornerMascot(
                                  mascot: Mascot.bunny,
                                  size: mascotSize,
                                  side: MascotSide.left,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    if (!widget.isReview)
                      SoftEntrance(
                        child: Text(
                          '${'★' * calculateStars(correctAnswers, totalTasks)}'
                          '${'☆' * (3 - calculateStars(correctAnswers, totalTasks))}',
                          semanticsLabel:
                              'Звёзд: ${calculateStars(correctAnswers, totalTasks)} из 3',
                          style: const TextStyle(
                            fontSize: 32,
                            color: AppStyle.yellow,
                          ),
                        ),
                      ),
                    Text(
                      correctAnswers * 100 >= totalTasks * 80
                          ? 'Ты молодец!'
                          : 'Продолжай, у тебя получится!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Правильных ответов',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$correctAnswers / $totalTasks',
                      style: const TextStyle(
                        fontSize: 40,
                        color: AppStyle.yellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${(correctAnswers * 100 / totalTasks).round()}% правильных ответов',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20),
                    ),
                    if (_best != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Лучший результат: ${_best!.correct} / ${_best!.total} (${_best!.percent}%)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ],
                    if (widget.isReview)
                      const Text(
                        'Разбор ошибок завершён',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_saving)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Сохраняем прогресс…', textAlign: TextAlign.center),
              ),
            if (_saveFailed)
              TextButton(
                onPressed: _saveProgress,
                child: const Text('Не удалось сохранить. Повторить'),
              ),
            if (widget.levelId != null) ...[
              if (_level != null) ...[
                ElevatedButton(
                  onPressed: () => _open(_level!.build),
                  child: const Text('Повторить'),
                ),
                const SizedBox(height: 12),
              ],
            ],
            if (widget.reviewBuilder != null) ...[
              ElevatedButton(
                onPressed: () => _open(widget.reviewBuilder!),
                child: const Text('Повторить ошибки'),
              ),
              const SizedBox(height: 12),
            ],
            if (widget.levelId != null || widget.isReview) ...[
              ElevatedButton(
                onPressed: () => _open(
                  (_) =>
                      LearningPathScreen(progressStore: widget.progressStore),
                ),
                child: const Text('К уровням'),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Домой'),
            ),
          ],
        ),
      ),
    ),
  );
}
