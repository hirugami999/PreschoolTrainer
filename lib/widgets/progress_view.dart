import 'package:flutter/material.dart';

import '../progress/progress_store.dart';
import 'app_scaffold.dart';

class ProgressView extends StatefulWidget {
  final String title;
  final ProgressStore store;
  final Widget Function(BuildContext, ProgressStore) builder;

  const ProgressView({
    super.key,
    required this.title,
    required this.store,
    required this.builder,
  });

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  late Future<void> _loading = widget.store.load();

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: widget.title,
    child: FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Не удалось загрузить прогресс',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {
                    _loading = widget.store.load();
                  }),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => widget.builder(context, widget.store),
        );
      },
    ),
  );
}
