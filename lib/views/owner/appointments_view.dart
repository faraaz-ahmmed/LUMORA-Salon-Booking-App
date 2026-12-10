
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking_model.dart';
import '../../viewmodels/booking_viewmodel.dart';

class AppointmentsView extends StatelessWidget {
  const AppointmentsView({super.key});

  static const Color yellow = Color(0xFFFFD700);
  static const Color darkGrey = Color(0xFF171717);

  @override
  Widget build(BuildContext context) {
    final ownerId = FirebaseAuth.instance.currentUser?.uid;

    if (ownerId == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login again.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Appointments',
          style: TextStyle(
            color: yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<BookingModel>>(
        stream: context
            .read<BookingViewModel>()
            .ownerBookings(ownerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: yellow,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          final bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_busy,
                    size: 65,
                    color: yellow,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No appointments yet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Customer bookings will appear here.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              return _bookingCard(context, bookings[index]);
            },
          );
        },
      ),
    );
  }

  Widget _bookingCard(
    BuildContext context,
    BookingModel booking,
  ) {
    final date =
        '${booking.bookingDate.day.toString().padLeft(2, '0')}/'
        '${booking.bookingDate.month.toString().padLeft(2, '0')}/'
        '${booking.bookingDate.year}';

    return Card(
      color: darkGrey,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: yellow.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.person,
                  color: yellow,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.customerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
                _statusBadge(booking.status),
              ],
            ),

            const Divider(color: Colors.white24),

            _detailRow('Service', booking.serviceName),
            _detailRow('Date', date),
            _detailRow('Time', booking.bookingTime),
            _detailRow('Duration', '${booking.duration} minutes'),
            _detailRow('Price', 'PKR ${booking.price}'),

            const SizedBox(height: 14),

            if (booking.status == 'pending')
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: 'Accept',
                      color: Colors.green,
                      onPressed: () => _updateStatus(
                        context,
                        booking.id,
                        'accepted',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _actionButton(
                      label: 'Reject',
                      color: Colors.red,
                      onPressed: () => _updateStatus(
                        context,
                        booking.id,
                        'rejected',
                      ),
                    ),
                  ),
                ],
              ),

            if (booking.status == 'accepted')
              SizedBox(
                width: double.infinity,
                child: _actionButton(
                  label: 'Mark Completed',
                  color: yellow,
                  textColor: Colors.black,
                  onPressed: () => _updateStatus(
                    context,
                    booking.id,
                    'completed',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 95,
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'accepted':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
    Color textColor = Colors.white,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }

  Future<void> _updateStatus(
    BuildContext context,
    String bookingId,
    String status,
  ) async {
    final viewModel = context.read<BookingViewModel>();

    final success = await viewModel.updateBookingStatus(
      bookingId: bookingId,
      status: status,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Booking ${status.toUpperCase()} successfully.'
              : viewModel.errorMessage ?? 'Could not update booking.',
        ),
      ),
    );
  }
}
