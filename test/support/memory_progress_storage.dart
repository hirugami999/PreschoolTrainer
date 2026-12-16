import 'package:preschool_trainer/progress/progress_store.dart';

class MemoryProgressStorage implements ProgressStorage {
  String? value;
  int writes = 0;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<String?> read() async {
    if (failRead) throw StateError('Read failed');
    return value;
  }

  @override
  Future<void> write(String value) async {
    writes++;
    if (failWrite) throw StateError('Write failed');
    this.value = value;
  }
}
