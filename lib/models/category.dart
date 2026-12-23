/// Modello della categoria (tabella `categories`).
class Category {
  final String id;
  final String name;
  final String icon;
  final String color; // stringa esadecimale AARRGGBB

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  factory Category.fromMap(Map<String, dynamic> m) => Category(
    id: m['id'] as String,
    name: m['name'] as String,
    icon: (m['icon'] as String?) ?? 'category',
    color: (m['color'] ?? 'FF9E9E9E').toString(),
  );

  Map<String, dynamic> toMap() => {'name': name, 'icon': icon, 'color': color};

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
