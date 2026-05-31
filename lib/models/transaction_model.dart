class TransactionModel {
  final String? id;
  final String title;
  final double amount;
  final String date;
  final String? message;
  final String? contactEmail;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.message,
    this.contactEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date,
      'message': message,
      'contactEmail': contactEmail,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return TransactionModel(
      id: docId ?? map['id'],
      title: map['title'],
      amount: map['amount'],
      date: map['date'],
      message: map['message'],
      contactEmail: map['contactEmail'],
    );
  }
}
