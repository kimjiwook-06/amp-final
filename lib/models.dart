class ItemDraft {
  const ItemDraft({
    required this.name,
    required this.location,
    this.color = '',
    this.use = '',
    this.photo = '',
    this.icon = 'box',
  });

  final String name, location, color, use, photo, icon;
  static const samplePhoto = 'sample:drawer';

  Map<String, Object?> toJson() => {
    'name': name,
    'location': location,
    'color': color,
    'use': use,
    'photo': photo,
    'icon': icon,
  };
}

class Item {
  const Item({
    required this.id,
    required this.draft,
    this.updatedAt,
    this.foundAt,
    this.x,
    this.y,
  });

  final int id;
  final ItemDraft draft;
  final DateTime? updatedAt, foundAt;
  final double? x, y;

  String get name => draft.name;
  String get location => draft.location;
  String get icon => draft.icon;

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json['id'] as int,
    draft: ItemDraft(
      name: json['name'] as String,
      location: json['location'] as String,
      color: json['color'] as String? ?? '',
      use: json['use'] as String? ?? '',
      icon: json['icon'] as String? ?? 'box',
      photo:
          json['photo'] as String? ??
          (json['x'] == null ? '' : ItemDraft.samplePhoto),
    ),
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    foundAt: DateTime.tryParse(json['foundAt'] as String? ?? ''),
    x: (json['x'] as num?)?.toDouble(),
    y: (json['y'] as num?)?.toDouble(),
  );

  bool matches(String query) {
    final haystack = [
      name,
      draft.color,
      draft.use,
      location,
    ].join(' ').toLowerCase();
    return query
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .every(haystack.contains);
  }
}
