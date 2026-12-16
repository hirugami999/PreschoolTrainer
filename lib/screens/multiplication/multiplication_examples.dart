import 'dart:math';

const multiplicationTaskCount = 20;

enum TableMode { multiplication, division, mixed }

class MultiplicationExample {
  final int left;
  final int right;
  final bool isDivision;

  const MultiplicationExample(this.left, this.right, {this.isDivision = false});

  int get answer => isDivision ? left ~/ right : left * right;
  String get expression => '$left ${isDivision ? '÷' : '×'} $right';
}

List<MultiplicationExample> generateMultiplicationExamples(
  Random random, {
  int? factor,
}) {
  if (factor != null && (factor < 2 || factor > 10)) {
    throw RangeError.range(factor, 2, 10, 'factor');
  }
  final pool = [
    for (var left = factor ?? 2; left <= (factor ?? 10); left++)
      for (var right = factor == null ? 2 : 1; right <= 10; right++)
        MultiplicationExample(left, right),
  ];
  return _generateSeries(pool, random);
}

List<MultiplicationExample> generateDivisionExamples(
  Random random, {
  int? divisor,
}) {
  if (divisor != null && (divisor < 2 || divisor > 10)) {
    throw RangeError.range(divisor, 2, 10, 'divisor');
  }
  final pool = [
    for (var selected = divisor ?? 2; selected <= (divisor ?? 10); selected++)
      for (var quotient = 1; quotient <= 10; quotient++)
        MultiplicationExample(selected * quotient, selected, isDivision: true),
  ];
  return _generateSeries(pool, random);
}

List<MultiplicationExample> generateMixedTableExamples(Random random) => [
  ...generateMultiplicationExamples(random).take(10),
  ...generateDivisionExamples(random).take(10),
]..shuffle(random);

List<MultiplicationExample> _generateSeries(
  List<MultiplicationExample> pool,
  Random random,
) {
  final examples = <MultiplicationExample>[];
  while (examples.length < multiplicationTaskCount) {
    final batch = [...pool]..shuffle(random);
    if (examples.isNotEmpty &&
        batch.first.expression == examples.last.expression) {
      final first = batch.first;
      batch[0] = batch[1];
      batch[1] = first;
    }
    examples.addAll(batch.take(multiplicationTaskCount - examples.length));
  }
  return examples;
}

List<int> generateMultiplicationAnswers(
  MultiplicationExample example,
  Random random,
) {
  final answer = example.answer;
  if (example.isDivision) {
    final candidates =
        <int>{
              example.right,
              for (final offset in [-3, -2, -1, 1, 2, 3]) answer + offset,
            }
            .where((value) => value >= 0 && value <= 10 && value != answer)
            .toList()
          ..shuffle(random);
    return [answer, ...candidates.take(3)]..shuffle(random);
  }
  final candidates =
      <int>{
            answer - example.left,
            answer + example.left,
            answer - example.right,
            answer + example.right,
            for (final offset in [-10, -2, -1, 1, 2, 10]) answer + offset,
          }
          .where((value) => value >= 0 && value <= 100 && value != answer)
          .toList()
        ..shuffle(random);
  return [answer, ...candidates.take(3)]..shuffle(random);
}
