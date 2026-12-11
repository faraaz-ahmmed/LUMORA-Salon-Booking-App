
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking_model.dart';

class BookingService {
  BookingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('bookings');

  CollectionReference<Map<String, dynamic>> get _slots =>
      _firestore.collection('booking_slots');

  // Convert 12-hour time (11:30 PM) into minutes from midnight.
  int _timeToMinutes(String time) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(time.trim());

    if (match == null) {
      throw ArgumentError(
        'Invalid time format. Please select a valid booking time.',
      );
    }

    int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    final String period = match.group(3)!.toUpperCase();

    if (hour < 1 || hour > 12 || minute < 0 || minute > 59) {
      throw ArgumentError('Invalid booking time.');
    }

    if (period == 'AM') {
      if (hour == 12) hour = 0;
    } else {
      if (hour != 12) hour += 12;
    }

    return hour * 60 + minute;
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  String _minuteSlotId(
    String ownerId,
    DateTime date,
    int minuteOfDay,
  ) {
    final DateTime slotDate = date.add(
      Duration(days: minuteOfDay ~/ 1440),
    );

    final int minute = minuteOfDay % 1440;
    final int hour = minute ~/ 60;
    final int minutePart = minute % 60;

    final String datePart =
        '${slotDate.year}${_twoDigits(slotDate.month)}${_twoDigits(slotDate.day)}';

    return '${ownerId}_${datePart}_${_twoDigits(hour)}${_twoDigits(minutePart)}';
  }

  List<DocumentReference<Map<String, dynamic>>> _getSlotRefs({
    required String ownerId,
    required DateTime bookingDate,
    required String bookingTime,
    required int duration,
  }) {
    final int startMinute = _timeToMinutes(bookingTime);

    return List.generate(
      duration,
      (index) => _slots.doc(
        _minuteSlotId(ownerId, bookingDate, startMinute + index),
      ),
    );
  }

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
    if (duration <= 0 || duration > 400) {
      throw ArgumentError('Booking duration must be between 1 and 400 minutes.');
    }

    if (bookingTime.trim().isEmpty) {
      throw ArgumentError('Booking time is required.');
    }

    final DocumentReference<Map<String, dynamic>> bookingRef =
        _bookings.doc();

    final slotRefs = _getSlotRefs(
      ownerId: ownerId,
      bookingDate: bookingDate,
      bookingTime: bookingTime,
      duration: duration,
    );

    await _firestore.runTransaction((transaction) async {
      // Read every minute before writing anything.
      final snapshots = <DocumentSnapshot<Map<String, dynamic>>>[];

      for (final slotRef in slotRefs) {
        snapshots.add(await transaction.get(slotRef));
      }

      // If even one minute is already booked, stop the transaction.
      final bool isBooked = snapshots.any((snapshot) => snapshot.exists);

      if (isBooked) {
        throw StateError(
          'معذرت! اس وقت پر پہلے ہی ایک بکنگ ہو چکی ہے۔ '
          'براہِ کرم کوئی دوسرا وقت منتخب کریں۔',
        );
      }

      final booking = BookingModel(
        id: bookingRef.id,
        customerId: customerId,
        customerName: customerName,
        serviceId: serviceId,
        serviceName: serviceName,
        ownerId: ownerId,
        bookingDate: bookingDate,
        bookingTime: bookingTime,
        price: price,
        duration: duration,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      transaction.set(bookingRef, {
        ...booking.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Lock every minute covered by this booking.
      for (final slotRef in slotRefs) {
        transaction.set(slotRef, {
          'bookingId': bookingRef.id,
          'ownerId': ownerId,
          'customerId': customerId,
          'bookingDate': Timestamp.fromDate(bookingDate),
          'bookingTime': bookingTime,
          'status': 'pending',
        });
      }
    });

    return bookingRef.id;
  }

  Stream<List<BookingModel>> customerBookings(String customerId) {
    return _bookings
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

  Stream<List<BookingModel>> ownerBookings(String ownerId) {
    return _bookings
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

  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    final bookingRef = _bookings.doc(bookingId);

    await _firestore.runTransaction((transaction) async {
      final bookingSnapshot = await transaction.get(bookingRef);

      if (!bookingSnapshot.exists) {
        throw StateError('Booking not found.');
      }

      final data = bookingSnapshot.data()!;
      final String oldStatus = data['status'] as String;

      final bool validTransition =
          (oldStatus == 'pending' &&
              (status == 'accepted' || status == 'rejected')) ||
          (oldStatus == 'accepted' && status == 'completed');

      if (!validTransition) {
        throw StateError('This booking status cannot be changed.');
      }

      List<DocumentReference<Map<String, dynamic>>> slotRefs = [];

      if (status == 'rejected') {
        final Timestamp dateTimestamp =
            data['bookingDate'] as Timestamp;

        final DateTime bookingDate = dateTimestamp.toDate();

        slotRefs = _getSlotRefs(
          ownerId: data['ownerId'] as String,
          bookingDate: bookingDate,
          bookingTime: data['bookingTime'] as String,
          duration: data['duration'] as int,
        );

        // Read locks before deleting them.
        for (final slotRef in slotRefs) {
          await transaction.get(slotRef);
        }
      }

      transaction.update(bookingRef, {
        'status': status,
      });

      if (status == 'rejected') {
        for (final slotRef in slotRefs) {
          transaction.delete(slotRef);
        }
      }
    });
  }
}
