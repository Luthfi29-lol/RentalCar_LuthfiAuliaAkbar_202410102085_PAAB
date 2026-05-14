class BookingModel {
  final String? id;
  final String? bookingCode;
  final String? startDate;
  final String? endDate;
  final int? totalPrice;
  final String? status;
  final String? paymentStatus;
  final String? pickupLocation;
  final String? returnLocation;
  final String? paymentId;

  BookingModel({
    this.id,
    this.bookingCode,
    this.startDate,
    this.endDate,
    this.totalPrice,
    this.status,
    this.paymentStatus,
    this.pickupLocation,
    this.returnLocation,
    this.paymentId,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'],
      bookingCode: json['bookingCode'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      totalPrice: json['totalPrice'],
      status: json['status'],
      paymentStatus: json['paymentStatus'],
      pickupLocation: json['pickupLocation'],
      returnLocation: json['returnLocation'],
    );
  }
}