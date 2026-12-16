import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:preschool_trainer/progress/level_catalog.dart';
import 'package:preschool_trainer/progress/level_ids.dart';
import 'package:preschool_trainer/progress/progress_store.dart';

import 'support/memory_progress_storage.dart';

void main() {
  test('Stars use exact percentages and actual task counts', () {
    for (final total in [1, 7, 10, 20, 100]) {
      for (var correct = 0; correct <= total; correct++) {
        final percent = correct / total * 100;
        final expected = percent >= 95
            ? 3
            : percent >= 80
            ? 2
            : percent >= 60
            ? 1
            : 0;
        expect(calculateStars(correct, total), expected);
      }
    }
    expect(calculateStars(11, 20), 0);
    expect(calculateStars(12, 20), 1);
    expect(calculateStars(16, 20), 2);
    expect(calculateStars(19, 20), 3);
    expect(calculateStars(9, 10), 2);
    expect(calculateStars(10, 10), 3);
    for (final score in [(0, 0), (-1, 20), (21, 20)]) {
      expect(() => calculateStars(score.$1, score.$2), throwsArgumentError);
    }
  });

  test('All catalog levels have unique non-positional stable IDs', () {
    final levels = learningSections
        .expand((section) => section.levels)
        .toList();
    expect(learningSections.map((section) => section.title), [
      'Дошкола',
      'Переход через десяток',
      'Таблица умножения',
    ]);
    expect(levels, hasLength(65));
    expect(levels.map((level) => level.id).toSet(), hasLength(65));
    expect(LevelIds.step(1), 'preschool.plus.1');
    expect(LevelIds.composition(4, true), 'preschool.composition.4.missing');
    expect(LevelIds.crossing('plusSeven'), 'crossing.plusSeven');
    expect(LevelIds.multiplication(10), 'multiplication.10');
    expect(LevelIds.multiplication(null), 'multiplication.mixed');
    expect(LevelIds.division(2), 'division.2');
    expect(LevelIds.division(null), 'division.mixed');
    expect(
      LevelIds.multiplicationDivisionMixed,
      'multiplication_division.mixed',
    );
  });

  test(
    'Results restore into a new store and worse replays preserve best',
    () async {
      final storage = MemoryProgressStorage();
      final store = ProgressStore(storage);
      final id = LevelIds.step(1);
      await store.record(id, 8, 10);
      await store.record(id, 15, 20);
      expect(store.forLevel(id)!.correct, 8);
      expect(store.forLevel(id)!.total, 10);
      expect(store.forLevel(id)!.stars, 2);
      await store.record(id, 19, 20);
      await store.record(id, 0, 20);
      final restored = ProgressStore(storage);
      await restored.load();
      final result = restored.forLevel(id)!;
      expect(result.correct, 19);
      expect(result.total, 20);
      expect(result.stars, 3);
      expect(result.passed, isTrue);
      expect(result.attempts, 4);
      expect(storage.writes, 4);
    },
  );

  test('An equal percentage preserves the previous best result', () async {
    final store = ProgressStore(MemoryProgressStorage());
    await store.record('level', 8, 10);
    await store.record('level', 16, 20);
    expect(store.forLevel('level')!.total, 10);
    expect(store.forLevel('level')!.attempts, 2);
  });

  test('New division levels preserve existing serialized progress', () async {
    final storage = MemoryProgressStorage()
      ..value = jsonEncode({
        'version': 1,
        'levels': {
          'multiplication.2': {'correct': 19, 'total': 20, 'attempts': 3},
          'preschool.plus.1': {'correct': 10, 'total': 10, 'attempts': 2},
        },
      });
    final store = ProgressStore(storage);
    await store.load();
    await store.record(LevelIds.division(2), 16, 20);
    await store.record(LevelIds.multiplicationDivisionMixed, 12, 20);
    final restored = ProgressStore(storage);
    await restored.load();
    expect(restored.forLevel('multiplication.2')!.stars, 3);
    expect(restored.forLevel('multiplication.2')!.attempts, 3);
    expect(restored.forLevel('preschool.plus.1')!.correct, 10);
    expect(restored.forLevel('preschool.plus.1')!.total, 10);
    expect(restored.forLevel('preschool.plus.1')!.attempts, 2);
    expect(restored.forLevel('division.2')!.stars, 2);
    expect(restored.forLevel('multiplication_division.mixed')!.stars, 1);
  });

  test(
    'Zero-star completion is stored without marking the level passed',
    () async {
      final storage = MemoryProgressStorage();
      await ProgressStore(storage).record('level', 5, 20);
      final restored = ProgressStore(storage);
      await restored.load();
      expect(restored.forLevel('level')!.stars, 0);
      expect(restored.forLevel('level')!.passed, isFalse);
      expect(restored.forLevel('level')!.attempts, 1);
    },
  );

  test('Concurrent saves preserve levels and the highest score', () async {
    final storage = MemoryProgressStorage();
    final store = ProgressStore(storage);
    await Future.wait([
      store.record('one', 12, 20),
      store.record('two', 19, 20),
      store.record('one', 20, 20),
      store.record('one', 0, 20),
    ]);
    final restored = ProgressStore(storage);
    await restored.load();
    expect(restored.forLevel('one')!.correct, 20);
    expect(restored.forLevel('one')!.attempts, 3);
    expect(restored.forLevel('two')!.correct, 19);
  });

  test(
    'Failed write can be retried without losing the previous data',
    () async {
      final storage = MemoryProgressStorage();
      final store = ProgressStore(storage);
      await store.record('one', 12, 20);
      storage.failWrite = true;
      await expectLater(store.record('two', 19, 20), throwsStateError);
      expect(store.forLevel('two'), isNull);
      storage.failWrite = false;
      await store.record('two', 19, 20);
      expect(store.forLevel('one')!.stars, 1);
      expect(store.forLevel('two')!.attempts, 1);
    },
  );

  test(
    'Read failures and corrupt data never overwrite stored progress',
    () async {
      final storage = MemoryProgressStorage()..failRead = true;
      final store = ProgressStore(storage);
      await expectLater(store.record('one', 20, 20), throwsStateError);
      storage.failRead = false;
      storage.value = '{invalid';
      await expectLater(store.record('one', 20, 20), throwsFormatException);
      expect(storage.writes, 0);
      expect(storage.value, '{invalid');
      storage.value = jsonEncode({'version': 2, 'levels': {}});
      await expectLater(store.record('one', 20, 20), throwsFormatException);
      expect(storage.writes, 0);
      storage.value = null;
      await store.record('one', 20, 20);
      expect(store.forLevel('one')!.stars, 3);
    },
  );
}
