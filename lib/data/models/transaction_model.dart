import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String id;
  final double amount;
  final String note;
  final String type; // 'credit' or 'debit'
  final String categoryId;
  final String timestamp;
  final bool isSynced;
  final bool isDeleted;
  final String? categoryName; // For display purposes (from JOIN)

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.note,
    required this.type,
    required this.categoryId,
    required this.timestamp,
    this.isSynced = false,
    this.isDeleted = false,
    this.categoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category_id': categoryId,
      'timestamp': timestamp,
      'is_synced': isSynced ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      type: map['type'] as String,
      categoryId: map['category_id'] as String,
      timestamp: map['timestamp'] as String,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
      categoryName: map['category_name'] as String?,
    );
  }

  TransactionModel copyWith({
    String? id,
    double? amount,
    String? note,
    String? type,
    String? categoryId,
    String? timestamp,
    bool? isSynced,
    bool? isDeleted,
    String? categoryName,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  Map<String, dynamic> toApiMap() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category_id': categoryId,
      'timestamp': timestamp,
    };
  }

  @override
  List<Object?> get props => [
        id,
        amount,
        note,
        type,
        categoryId,
        timestamp,
        isSynced,
        isDeleted,
        categoryName,
      ];
}

