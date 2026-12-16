import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'progress/progress_scope.dart';
import 'progress/progress_store.dart';

void main() {
  runApp(const PreschoolApp());
}

class PreschoolApp extends StatelessWidget {
  final ProgressStore? progressStore;
  const PreschoolApp({super.key, this.progressStore});

  @override
  Widget build(BuildContext context) {
    return ProgressScope(
      store: progressStore ?? ProgressStore.instance,
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );
  }
}
