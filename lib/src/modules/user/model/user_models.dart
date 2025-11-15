import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? id;
  String name;
  String? mobileNo;
  String? avatarUrl;
  String email;
  DateTime createdAt;
  DateTime updatedAt;

  UserModel({
    this.id,
    required this.name,
    this.mobileNo,
    this.avatarUrl,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? mobileNo,
    String? email,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNo: mobileNo ?? this.mobileNo,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobileNo': mobileNo,
      'avatarUrl': avatarUrl,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      mobileNo: map['mobileNo'],
      email: map['email'] ?? '',
      avatarUrl: map['avatarUrl'] ?? "",
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']), // ✅ CORRECT NOW
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  @override
  String toString() {
    return "UserModel(name : $name, mobileNo : $mobileNo, email : $email, avatarUrl : $avatarUrl, createdAt : $createdAt, updated At : $updatedAt)";
  }
}
