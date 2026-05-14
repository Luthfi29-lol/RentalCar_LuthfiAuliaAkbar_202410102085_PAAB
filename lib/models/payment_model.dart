class PaymentDetailModel {
  final String? id;
  final String? paymentCode;
  final String? booking;
  final String? user;
  final int? amount;
  final String? method;
  final String? status;
  final String? bankName;
  final String? accountNumber;
  final String? transactionId;
  final String? paidAt;

  PaymentDetailModel({
    this.id,
    this.paymentCode,
    this.booking,
    this.user,
    this.amount,
    this.method,
    this.status,
    this.bankName,
    this.accountNumber,
    this.transactionId,
    this.paidAt,
  });

  factory PaymentDetailModel.fromJson(Map<String, dynamic> json) {
  return PaymentDetailModel(
    id: json['_id']?.toString(),
    paymentCode: json['paymentCode']?.toString() ?? 'N/A',
    amount: json['amount'] is int ? json['amount'] : int.tryParse(json['amount']?.toString() ?? '0'),
    method: json['method']?.toString() ?? '-',
    status: json['status']?.toString() ?? '-',
    bankName: json['bankName']?.toString() ?? '-',
    accountNumber: json['accountNumber']?.toString() ?? '-',
    transactionId: json['transactionId']?.toString() ?? '-',
    paidAt: json['paidAt']?.toString(),
  );
}
}

class PaymentRequest {
  final String bookingId;
  final String method;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String? transactionId;
  final String? notes;

  PaymentRequest({
    required this.bookingId,
    this.method = 'transfer_bank',
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    this.transactionId,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      "bookingId": bookingId,
      "method": method,
      "bankName": bankName,
      "accountNumber": accountNumber,
      "accountName": accountName,
      "transactionId": transactionId ?? "",
      "notes": notes ?? "",
    };
  }
}
