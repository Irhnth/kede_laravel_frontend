class Category {
  final int? id;
  final String name;
  final int itemCount;
  final String iconPath;

  const Category({
    this.id,
    required this.name,
    required this.itemCount,
    required this.iconPath,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      itemCount: json['item_count'] ?? 0,
      iconPath: json['icon_path'],
    );
  }
}