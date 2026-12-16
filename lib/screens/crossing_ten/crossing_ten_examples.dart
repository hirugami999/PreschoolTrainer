import 'dart:math';

const crossingTenTaskCount = 20;

enum CrossingTenMode {
  addition('Сложение'),
  subtraction('Вычитание'),
  mixed('Смешанные примеры'),
  plusSeven('+7', step: 7),
  minusSeven('−7', step: -7),
  plusEight('+8', step: 8),
  minusEight('−8', step: -8),
  plusNine('+9', step: 9),
  minusNine('−9', step: -9);

  final String title;
  final int? step;

  const CrossingTenMode(this.title, {this.step});
}

class CrossingTenExample {
  final int left;
  final int right;
  final bool isAddition;

  const CrossingTenExample(this.left, this.right, {required this.isAddition});

  int get answer => isAddition ? left + right : left - right;
  String get expression => '$left ${isAddition ? '+' : '−'} $right';
}

List<CrossingTenExample> generateCrossingTenExamples(
  CrossingTenMode mode,
  Random random,
) {
  final additions = <CrossingTenExample>[
    for (var left = 2; left <= 9; left++)
      for (var right = 11 - left; right <= 9; right++)
        CrossingTenExample(left, right, isAddition: true),
  ];
  final subtractions = <CrossingTenExample>[
    for (var left = 11; left <= 18; left++)
      for (var right = left - 9; right <= 9; right++)
        CrossingTenExample(left, right, isAddition: false),
  ];

  if (mode == CrossingTenMode.mixed) {
    return [
      ..._takeExamples(additions, crossingTenTaskCount ~/ 2, random),
      ..._takeExamples(subtractions, crossingTenTaskCount ~/ 2, random),
    ]..shuffle(random);
  }

  final isAddition = mode == CrossingTenMode.addition || (mode.step ?? 0) > 0;
  final pool = isAddition ? additions : subtractions;
  final step = mode.step;
  return _takeExamples(
    step == null
        ? pool
        : pool.where((example) => example.right == step.abs()).toList(),
    crossingTenTaskCount,
    random,
  );
}

List<CrossingTenExample> _takeExamples(
  List<CrossingTenExample> pool,
  int count,
  Random random,
) {
  final result = <CrossingTenExample>[];
  while (result.length < count) {
    final batch = [...pool]..shuffle(random);
    if (result.isNotEmpty && batch.first.expression == result.last.expression) {
      final first = batch.first;
      batch[0] = batch[1];
      batch[1] = first;
    }
    result.addAll(batch.take(count - result.length));
  }
  return result;
}
