import 'package:flutter/cupertino.dart';
import 'dart:math';
import 'package:my_app/models/task1_model.dart';

class My_Providers extends ChangeNotifier {
  final List<Task1> _allTask = [];

  List<Task1> get tasks1 => _allTask;
  void my_task_add(String title) {
    _allTask.add(Task1(
        id: Random().nextDouble().toString(),
        title: title,
        createdAt: DateTime.now()));
    notifyListeners();
  }

  void toggle(String id) {
    final tasks = _allTask.firstWhere((element) => element.id == id);
    tasks.isCompleted = !tasks.isCompleted;
    notifyListeners();
  }

  void my_task_delete(String id) {
    _allTask.removeWhere((element) => element.id == id);
    notifyListeners();
  }

  void clearCompleted() {
    tasks1.removeWhere((task) => task.isCompleted);
    notifyListeners();
  }

  int get completed_count =>
      _allTask.where((element) => element.isCompleted).length;
}
