import 'package:flutter/widgets.dart';

import 'progress_store.dart';

class ProgressScope extends InheritedWidget {
  final ProgressStore store;

  const ProgressScope({super.key, required this.store, required super.child});

  static ProgressStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ProgressScope>()?.store ??
      ProgressStore.instance;

  @override
  bool updateShouldNotify(ProgressScope oldWidget) => store != oldWidget.store;
}
