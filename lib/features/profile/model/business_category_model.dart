/// A kind of business, e.g. "Informatique" (GET business-categories).
class BusinessCategoryModel {
  const BusinessCategoryModel({required this.id, required this.name});

  factory BusinessCategoryModel.fromJson(Map<String, dynamic> json) =>
      BusinessCategoryModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
      );

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is BusinessCategoryModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
