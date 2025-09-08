import 'dart:convert';

class User {
  String id;
  String name;
  DateTime created;
  DateTime updated;
  User({
    required this.id,
    required this.name,
    required this.created,
    required this.updated,
  });

  User copyWith({
    String? id,
    String? name,
    DateTime? created,
    DateTime? updated,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      created: created ?? this.created,
      updated: updated ?? this.updated,
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'created': created, 'updated': updated};
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      created: DateTime.fromMillisecondsSinceEpoch(map['created']),
      updated: DateTime.fromMillisecondsSinceEpoch(map['updated']),
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));

  @override
  String toString() {
    return 'User(id: $id, name: $name, created: $created, updated: $updated)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is User &&
        other.id == id &&
        other.name == name &&
        other.created == created &&
        other.updated == updated;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ created.hashCode ^ updated.hashCode;
  }
}

