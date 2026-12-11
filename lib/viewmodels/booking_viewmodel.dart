
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingViewModel extends ChangeNotifier {
  BookingViewModel(this._bookingService);

  final BookingService _bookingService;

  bool isLoading = false;
  String? error;

  String _friendlyError(Object exception) {
    if (exception is StateError) {
      return exception.message.toString();
    }

    if (exception is ArgumentError) {
      return exception.message.toString();
    }

    if (exception is FirebaseException) {
      switch (exception.code) {
        case 'permission-denied':
          return 'آپ کو یہ کام کرنے کی اجازت نہیں ہے۔';
        case 'unavailable':
          return 'انٹرنیٹ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';
        case 'deadline-exceeded':
          return 'درخواست میں زیادہ وقت لگ گیا۔ دوبارہ کوشش کریں۔';
        default:
          return 'بکنگ مکمل نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں۔';
      }
    }

    return 'Something went wrong. Please try again.';
  }

  Future<bool> createBooking({
    required String customerId,
    required String customerName,
    required String serviceId,
    required String serviceName,
    required String ownerId,
    required DateTime bookingDate,
    required String bookingTime,
    required double price,
    required int duration,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await _bookingService.createBooking(
        customerId: customerId,
        customerName: customerName,
        serviceId: serviceId,
        serviceName: serviceName,
        ownerId: ownerId,
        bookingDate: bookingDate,
        bookingTime: bookingTime,
        price: price,
        duration: duration,
      );

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = _friendlyError(e);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Stream<List<BookingModel>> customerBookings(String customerId) {
    return _bookingService.customerBookings(customerId);
  }

  Stream<List<BookingModel>> ownerBookings(String ownerId) {
    return _bookingService.ownerBookings(ownerId);
  }

  Future<bool> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    error = null;
    isLoading = true;
    notifyListeners();

    try {
      await _bookingService.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = _friendlyError(e);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
