enum NotificationType { locationReminder, budgetAlert, listShared, itemReminder }

class AppNotification {
  final String id;
  final String userId;
  final String message;
  final String? title;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedId;

  AppNotification({
    required this.id,
    required this.userId,
    required this.message,
    this.title,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.relatedId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'message': message,
      'title': title,
      'type': type.name,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'related_id': relatedId,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      message: map['message'] as String,
      title: map['title'] as String?,
      type: NotificationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => NotificationType.itemReminder,
      ),
      isRead: (map['is_read'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      relatedId: map['related_id'] as String?,
    );
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    String? message,
    String? title,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    String? relatedId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      title: title ?? this.title,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      relatedId: relatedId ?? this.relatedId,
    );
  }
}
