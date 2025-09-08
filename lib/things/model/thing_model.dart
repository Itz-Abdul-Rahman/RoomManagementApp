import 'dart:convert';

class Things {
  String id;
  String userId;
  DateTime created;
  DateTime updated;
  Things({
    required this.id,
    required this.userId,
    required this.created,
    required this.updated,
  });

  Things copyWith({
    String? id,
    String? userId,
    DateTime? created,
    DateTime? updated,
  }) {
    return Things(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      created: created ?? this.created,
      updated: updated ?? this.updated,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'userId': userId, 'created': created, 'updated': updated};
  }

  factory Things.fromMap(Map<String, dynamic> map) {
    return Things(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      created: DateTime.fromMillisecondsSinceEpoch(map['created']),
      updated: DateTime.fromMillisecondsSinceEpoch(map['updated']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Things.fromJson(String source) => Things.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Things(id: $id, userId: $userId, created: $created, updated: $updated)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Things &&
        other.id == id &&
        other.userId == userId &&
        other.created == created &&
        other.updated == updated;
  }

  @override
  int get hashCode {
    return id.hashCode ^ userId.hashCode ^ created.hashCode ^ updated.hashCode;
  }
}
