
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String customerId;
  final String customerName;
  final String serviceId;
  final String serviceName;
  final String ownerId;
  final DateTime bookingDate;
  final String bookingTime;
  final double price;
  final int duration;
  final String status;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.serviceId,
    required this.serviceName,
    required this.ownerId,
    required this.bookingDate,
    required this.bookingTime,
    required this.price,
    required this.duration,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'ownerId': ownerId,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'bookingTime': bookingTime,
      'price': price,
      'duration': duration,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BookingModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return BookingModel(
      id: id,
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      ownerId: map['ownerId'] ?? '',
      bookingDate: (map['bookingDate'] as Timestamp).toDate(),
      bookingTime: map['bookingTime'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      duration: (map['duration'] as num?)?.toInt() ?? 0,
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate()
          ?? DateTime.now(),
    );
  }
}
