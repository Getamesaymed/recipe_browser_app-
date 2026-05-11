class MealCategory {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  const MealCategory({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: (json['idCategory'] as String?) ?? '',
      name: (json['strCategory'] as String?) ?? 'Unknown',
      thumbnailUrl: (json['strCategoryThumb'] as String?) ?? '',
      description: (json['strCategoryDescription'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idCategory': id,
      'strCategory': name,
      'strCategoryThumb': thumbnailUrl,
      'strCategoryDescription': description,
    };
  }

  MealCategory copyWith({
    String? id,
    String? name,
    String? thumbnailUrl,
    String? description,
  }) {
    return MealCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      description: description ?? this.description,
    );
  }
}