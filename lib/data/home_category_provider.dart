import 'package:vamos_app/data/category_repository.dart';
import 'package:vamos_app/models/category_model.dart';
import 'package:vamos_app/models/task_model.dart';

/// Builds the Home category bar from the full catalog + current tasks.
///
/// Only categories that currently have at least one assigned task are returned.
class HomeCategoryProvider {
  const HomeCategoryProvider();

  List<CategoryModel> categoriesWithTasks({
    required CategoryRepository repository,
    required List<TaskModel> tasks,
  }) {
    final Set<String> used = <String>{
      for (final TaskModel task in tasks)
        if (task.category.trim().isNotEmpty) task.category.trim(),
    };

    return repository
        .getAllCategories()
        .where((CategoryModel category) => used.contains(category.name))
        .toList(growable: false);
  }

  List<String> categoryNamesWithTasks({
    required CategoryRepository repository,
    required List<TaskModel> tasks,
  }) {
    return categoriesWithTasks(repository: repository, tasks: tasks)
        .map((CategoryModel category) => category.name)
        .toList(growable: false);
  }
}
