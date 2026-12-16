// These persisted IDs must stay independent of titles and list positions.
abstract final class LevelIds {
  static String step(int step) =>
      'preschool.${step > 0 ? 'plus' : 'minus'}.${step.abs()}';
  static const mixedToTen = 'preschool.mixed_one';
  static String composition(int number, bool missing) =>
      'preschool.composition.$number.${missing ? 'missing' : 'examples'}';
  static String crossing(String mode) => 'crossing.$mode';
  static String multiplication(int? factor) =>
      'multiplication.${factor ?? 'mixed'}';
  static String division(int? divisor) => 'division.${divisor ?? 'mixed'}';
  static const multiplicationDivisionMixed = 'multiplication_division.mixed';
}
