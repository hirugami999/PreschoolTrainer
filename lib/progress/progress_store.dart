import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

int calculateStars(int correct, int total) {
  if (total <= 0 || correct < 0 || correct > total) {
    throw ArgumentError('Invalid completed training score');
  }
  if (correct * 100 >= total * 95) return 3;
  if (correct * 100 >= total * 80) return 2;
  if (correct * 100 >= total * 60) return 1;
  return 0;
}

class LevelProgress {
  final int correct;
  final int total;
  final int attempts;

  const LevelProgress(this.correct, this.total, this.attempts);

  int get stars => calculateStars(correct, total);
  bool get passed => stars > 0;
  int get percent => (correct * 100 / total).round();

  Map<String, int> toJson() => {
    'correct': correct,
    'total': total,
    'attempts': attempts,
  };

  factory LevelProgress.fromJson(Map<String, dynamic> json) {
    final correct = json['correct'] as int;
    final total = json['total'] as int;
    final attempts = json['attempts'] as int;
    calculateStars(correct, total);
    if (attempts < 1) throw const FormatException('Invalid attempt count');
    return LevelProgress(correct, total, attempts);
  }
}

abstract interface class ProgressStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class PreferencesProgressStorage implements ProgressStorage {
  static const key = 'preschool_trainer.progress.v1';
  final SharedPreferencesAsync? _providedPreferences;
  late final SharedPreferencesAsync preferences =
      _providedPreferences ?? SharedPreferencesAsync();

  PreferencesProgressStorage({SharedPreferencesAsync? preferences})
    : _providedPreferences = preferences;

  @override
  Future<String?> read() => preferences.getString(key);

  @override
  Future<void> write(String value) => preferences.setString(key, value);
}

class ProgressStore extends ChangeNotifier {
  static final instance = ProgressStore(PreferencesProgressStorage());

  final ProgressStorage storage;
  Map<String, LevelProgress> _levels = {};
  Future<void>? _loading;
  Future<void> _pending = Future.value();

  ProgressStore(this.storage);

  LevelProgress? forLevel(String id) => _levels[id];

  Future<void> load() => _loading ??= _load().catchError((Object error) {
    _loading = null;
    throw error;
  });

  Future<void> _load() async {
    final raw = await storage.read();
    if (raw != null) {
      final document = jsonDecode(raw) as Map<String, dynamic>;
      if (document['version'] != 1) {
        throw const FormatException('Unsupported progress version');
      }
      final levels = document['levels'] as Map<String, dynamic>;
      _levels = levels.map(
        (id, value) =>
            MapEntry(id, LevelProgress.fromJson(value as Map<String, dynamic>)),
      );
    }
    notifyListeners();
  }

  Future<void> record(String id, int correct, int total) {
    calculateStars(correct, total);
    if (id.isEmpty) throw ArgumentError.value(id, 'id');
    final operation = _pending.then((_) async {
      await load();
      final previous = _levels[id];
      final best =
          previous != null &&
              correct * previous.total <= previous.correct * total
          ? previous
          : LevelProgress(correct, total, 0);
      final result = LevelProgress(
        best.correct,
        best.total,
        (previous?.attempts ?? 0) + 1,
      );
      final updated = {..._levels, id: result};
      await storage.write(
        jsonEncode({
          'version': 1,
          'levels': updated.map((id, result) => MapEntry(id, result.toJson())),
        }),
      );
      _levels = updated;
      notifyListeners();
    });
    // A failed write must not prevent a later retry from being processed.
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
