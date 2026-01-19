enum ListStatus { active, completed, archived, template }

class ShoppingList {
  final String id;
  final String name;
  final String? description;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ListStatus status;
  final List<String> collaboratorIds;
  final String? color;
  final String? icon;

  ShoppingList({
    required this.id,
    required this.name,
    this.description,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.status = ListStatus.active,
    this.collaboratorIds = const [],
    this.color,
    this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'status': status.name,
      'collaborator_ids': collaboratorIds.join(','),
      'color': color,
      'icon': icon,
    };
  }

  factory ShoppingList.fromMap(Map<String, dynamic> map) {
    return ShoppingList(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      status: ListStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ListStatus.active,
      ),
      collaboratorIds: (map['collaborator_ids'] as String?)?.isNotEmpty == true
          ? (map['collaborator_ids'] as String).split(',')
          : [],
      color: map['color'] as String?,
      icon: map['icon'] as String?,
    );
  }

  ShoppingList copyWith({
    String? id,
    String? name,
    String? description,
    String? ownerId,
    DateTime? createdAt,
    DateTime? updatedAt,
    ListStatus? status,
    List<String>? collaboratorIds,
    String? color,
    String? icon,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      collaboratorIds: collaboratorIds ?? this.collaboratorIds,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }
}
