import 'package:flutter/foundation.dart';
import 'package:vamos_app/models/category_model.dart';

/// Complete catalog of user-created categories.
///
/// Never filters by task assignment — that is [HomeCategoryProvider]'s job.
///
/// Use [CategoryRepository.shared] everywhere. Do not construct additional
/// instances — that creates separate category lists.
class CategoryRepository extends ChangeNotifier {
  CategoryRepository();

  /// Single app-wide catalog. All screens must use this instance.
  static final CategoryRepository shared = CategoryRepository();

  final List<CategoryModel> _categories = <CategoryModel>[];

  /// Returns every user-created category (unfiltered).
  List<CategoryModel> getAllCategories() {
    return List<CategoryModel>.unmodifiable(_categories);
  }

  /// Convenience names for pickers and chips.
  List<String> getAllCategoryNames() {
    return _categories.map((CategoryModel c) => c.name).toList(growable: false);
  }

  bool get isEmpty => _categories.isEmpty;

  CategoryModel? findByName(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    for (final CategoryModel category in _categories) {
      if (category.name == trimmed) {
        return category;
      }
    }
    return null;
  }

  bool containsName(String name) => findByName(name) != null;

  /// Adds a category if missing. Returns the existing or newly created model.
  CategoryModel add(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name must not be empty');
    }
    final CategoryModel? existing = findByName(trimmed);
    if (existing != null) {
      return existing;
    }
    final CategoryModel created = CategoryModel(name: trimmed);
    _categories.add(created);
    notifyListeners();
    return created;
  }

  /// Removes a category from the catalog.
  /// Returns true when something was removed.
  bool delete(String name) {
    final String trimmed = name.trim();
    final int index = _categories.indexWhere(
      (CategoryModel c) => c.name == trimmed,
    );
    if (index < 0) {
      return false;
    }
    _categories.removeAt(index);
    notifyListeners();
    return true;
  }

  /// Ensures each name exists in the catalog.
  void mergeNames(Iterable<String> names) {
    bool changed = false;
    for (final String raw in names) {
      final String trimmed = raw.trim();
      if (trimmed.isEmpty || findByName(trimmed) != null) {
        continue;
      }
      _categories.add(CategoryModel(name: trimmed));
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}
