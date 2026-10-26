import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:room_mates/src/src.dart';

class UserModel {
  String? id;
  String name;
  String? mobileNo;
  String? avatarUrl;
  String email;
  UserType userType;
  DateTime createdAt;
  DateTime updatedAt;

  UserModel({
    this.id,
    required this.name,
    this.mobileNo,
    this.avatarUrl,
    required this.email,
    required this.userType,
    required this.createdAt,
    required this.updatedAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? mobileNo,
    String? email,
    String? avatarUrl,
    UserType? userType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNo: mobileNo ?? this.mobileNo,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// A single, centrally defined flag for admin-only app features.
  bool get isAdmin => userType == UserType.admin;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobileNo': mobileNo,
      'avatarUrl': avatarUrl,
      'email': email,
      'userType': userType.userType,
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
      userType: (map["userType"] as String).toUserTypeEnum(),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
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
    return "UserModel(name : $name, mobileNo : $mobileNo, email : $email, avatarUrl : $avatarUrl,userType : $userType, createdAt : $createdAt, updated At : $updatedAt)";
  }
}
