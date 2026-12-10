
import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingViewModel extends ChangeNotifier {
  final BookingService _bookingService;

  BookingViewModel(this._bookingService);

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Create a new appointment.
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
    _setLoading(true);
    _setError(null);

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

      return true;
    } catch (e) {
      _setError(_friendlyError(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Customer's real-time bookings.
  Stream<List<BookingModel>> customerBookings(String customerId) {
    return _bookingService.customerBookings(customerId);
  }

  // Owner's real-time bookings.
  Stream<List<BookingModel>> ownerBookings(String ownerId) {
    return _bookingService.ownerBookings(ownerId);
  }

  // Owner updates appointment status.
  Future<bool> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await _bookingService.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );

      return true;
    } catch (e) {
      _setError(_friendlyError(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _friendlyError(Object error) {
    if (error is StateError) {
      return error.message;
    }

    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Invalid booking details.';
    }

    return 'Something went wrong. Please try again.';
  }
}
