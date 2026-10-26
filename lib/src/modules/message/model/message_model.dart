import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String? id;
  final String chatId;
  final String message;
  final String senderId;
  final String receiverId;
  final DateTime? sentOn;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MessageModel({
    this.id,
    required this.chatId,
    required this.message,
    required this.senderId,
    required this.receiverId,
    this.sentOn,
    this.createdAt,
    this.updatedAt,
  });

  /// Returns one stable ID for a two-person conversation.
  static String conversationId(String firstUserId, String secondUserId) {
    final ids = [firstUserId, secondUserId]..sort();
    return ids.join('_');
  }

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? message,
    String? senderId,
    String? receiverId,
    DateTime? sentOn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      message: message ?? this.message,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      sentOn: sentOn ?? this.sentOn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 🔥 Firestore write
  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'sentOn':
          sentOn != null
              ? Timestamp.fromDate(sentOn!.toUtc())
              : FieldValue.serverTimestamp(),
      'createdAt':
          createdAt != null
              ? Timestamp.fromDate(createdAt!.toUtc())
              : FieldValue.serverTimestamp(),
      'updatedAt':
          updatedAt != null
              ? Timestamp.fromDate(updatedAt!.toUtc())
              : FieldValue.serverTimestamp(),
    };
  }

  /// 🔥 Firestore read
  factory MessageModel.fromMap(Map<String, dynamic> map, String documentId) {
    return MessageModel(
      id: documentId,
      chatId: map['chatId'] ?? '',
      message: map['message'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      sentOn: (map['sentOn'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() =>
      'Message(id: $id, message: $message,chatId : $chatId sender: $senderId)';
}
