/// A user-created category. Shared identity across Home and Add/Edit.
class CategoryModel {
  /// Stable identity across renames/updates.
  final Object identity;

  final String name;

  CategoryModel({
    Object? identity,
    required this.name,
  }) : identity = identity ?? Object();

  CategoryModel copyWith({String? name}) {
    return CategoryModel(
      identity: identity,
      name: name ?? this.name,
    );
  }

  @override
  String toString() => name;
}
