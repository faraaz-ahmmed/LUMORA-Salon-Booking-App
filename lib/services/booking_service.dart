
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Create a unique ID for each owner's date and time slot.
  String _slotId({
    required String ownerId,
    required DateTime date,
    required String time,
  }) {
    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final safeTime = time.trim().replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );

    return '${ownerId}_${dateKey}_$safeTime';
  }

  // Create a new booking and prevent double booking.
  Future<String> createBooking({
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
    if (bookingTime.trim().isEmpty) {
      throw ArgumentError('Booking time is required.');
    }

    final dateOnly = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
    );

    final bookingRef = _firestore.collection('bookings').doc();

    final slotRef = _firestore
        .collection('booking_slots')
        .doc(
          _slotId(
            ownerId: ownerId,
            date: dateOnly,
            time: bookingTime,
          ),
        );

    final booking = BookingModel(
      id: bookingRef.id,
      customerId: customerId,
      customerName: customerName,
      serviceId: serviceId,
      serviceName: serviceName,
      ownerId: ownerId,
      bookingDate: dateOnly,
      bookingTime: bookingTime,
      price: price,
      duration: duration,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    await _firestore.runTransaction((transaction) async {
      final slotSnapshot = await transaction.get(slotRef);

      if (slotSnapshot.exists) {
        throw StateError(
          'This time slot is already booked. Please select another time.',
        );
      }

      transaction.set(bookingRef, booking.toMap());

      transaction.set(slotRef, {
        'bookingId': bookingRef.id,
        'ownerId': ownerId,
        'customerId': customerId,
        'bookingDate': Timestamp.fromDate(dateOnly),
        'bookingTime': bookingTime,
        'status': 'pending',
      });
    });

    return bookingRef.id;
  }

  // Get customer's bookings in real time.
  Stream<List<BookingModel>> customerBookings(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();

      bookings.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return bookings;
    });
  }

  // Get owner's bookings in real time.
  Stream<List<BookingModel>> ownerBookings(String ownerId) {
    return _firestore
        .collection('bookings')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();

      bookings.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return bookings;
    });
  }

  // Update booking status.
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    const allowedStatuses = [
      'pending',
      'accepted',
      'rejected',
      'completed',
    ];

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError('Invalid booking status.');
    }

    final bookingRef =
        _firestore.collection('bookings').doc(bookingId);

    await _firestore.runTransaction((transaction) async {
      final bookingSnapshot = await transaction.get(bookingRef);

      if (!bookingSnapshot.exists) {
        throw StateError('Booking not found.');
      }

      final data = bookingSnapshot.data()!;

      final bookingDate =
          (data['bookingDate'] as Timestamp).toDate();

      final bookingTime = data['bookingTime'] as String;
      final ownerId = data['ownerId'] as String;

      DocumentReference<Map<String, dynamic>>? slotRef;

      if (status == 'rejected') {
        slotRef = _firestore
            .collection('booking_slots')
            .doc(
              _slotId(
                ownerId: ownerId,
                date: bookingDate,
                time: bookingTime,
              ),
            );
      }

      DocumentSnapshot<Map<String, dynamic>>? slotSnapshot;

      if (slotRef != null) {
        slotSnapshot = await transaction.get(slotRef);
      }

      transaction.update(bookingRef, {
        'status': status,
      });

      // Release the time slot if the booking is rejected.
      if (slotRef != null &&
          slotSnapshot != null &&
          slotSnapshot.exists &&
          slotSnapshot.data()?['bookingId'] == bookingId) {
        transaction.delete(slotRef);
      }
    });
  }
}
