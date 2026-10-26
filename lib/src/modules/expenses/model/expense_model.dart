import '/src/src.dart';

class ExpenseModel {
  String? id;
  String userId;
  ExpenseType expenseType;
  DateTime dateOfPurchase;
  String? description;
  String? others;
  double rate;

  late DateTime createdAt;
  late DateTime updatedAt;
  ExpenseModel({
    this.id,
    required this.userId,
    required this.expenseType,
    required this.dateOfPurchase,
    this.description,
    this.others,
    required this.rate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    this.updatedAt = updatedAt ?? DateTime.now();
    this.createdAt = createdAt ?? DateTime.now();
  }

  ExpenseModel copyWith({
    String? id,
    String? userId,
    ExpenseType? expenseType,
    DateTime? dateOfPurchase,
    String? description,
    String? others,
    double? rate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      expenseType: expenseType ?? this.expenseType,
      dateOfPurchase: dateOfPurchase ?? this.dateOfPurchase,
      description: description ?? this.description,
      others: others ?? this.others,
      rate: rate ?? this.rate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};
    result.addAll({'userId': userId});
    result.addAll({'dateOfPurchase': Timestamp.fromDate(dateOfPurchase)});
    if (description != null) {
      result.addAll({'description': description});
    }
    result.addAll({'expenseType': expenseType.things});
    if (others != null) {
      result.addAll({'others': others});
    }
    result.addAll({'rate': rate});
    result.addAll({'createdAt': Timestamp.fromDate(createdAt)});
    result.addAll({'updatedAt': Timestamp.fromDate(updatedAt)});

    return result;
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, String id) {
    return ExpenseModel(
      id: id,
      userId: map['userId'] ?? '',
      expenseType: map['expenseType'].toString().toExpenseTypeEnum(),
      dateOfPurchase:
          (map['dateOfPurchase'] as Timestamp?)?.toDate() ?? DateTime.now(),
      description: map['description'] ?? "",
      others: map['others'] ?? "",
      rate: map['rate']?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // String toJson() => json.encode(toMap());

  // factory ExpenseModel.fromJson(String source) =>
  //     ExpenseModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ExpenceModel(id: $id,userId : $userId,thingType: $expenseType, dateOfPurchase: $dateOfPurchase,others : $others, description: $description, rate: $rate, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ExpenseModel &&
        other.id == id &&
        other.userId == userId &&
        other.expenseType == expenseType &&
        other.dateOfPurchase == dateOfPurchase &&
        other.description == description &&
        other.others == others &&
        other.rate == rate &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        expenseType.hashCode ^
        dateOfPurchase.hashCode ^
        description.hashCode ^
        others.hashCode ^
        rate.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}

class UserExpenseSummary {
  final String userId;
  final String userName;
  final String? avatarUrl;
  final double totalAmount;

  UserExpenseSummary({
    required this.userId,
    required this.userName,
    required this.totalAmount,
    this.avatarUrl,
  });

  @override
  String toString() {
    return "UserExpense (userId : $userId,userName : $userName,avatarUrl : $avatarUrl,totalAmount : $totalAmount)";
  }
}
