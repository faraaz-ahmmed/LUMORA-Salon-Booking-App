
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../models/service_model.dart';
import '../../models/working_hours_model.dart';
import '../../services/working_hours_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/booking_viewmodel.dart';

class BookingView extends StatefulWidget {
  final ServiceModel service;

  const BookingView({
    super.key,
    required this.service,
  });

  @override
  State<BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<BookingView> {
  static const Color black = Color(0xFF080808);
  static const Color yellow = Color(0xFFFFD700);

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final WorkingHoursService _workingHoursService =
      WorkingHoursService();

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year, now.month, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: yellow,
              onPrimary: black,
              surface: Color(0xFF171717),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: yellow,
              onPrimary: black,
              surface: Color(0xFF171717),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null && mounted) {
      setState(() => selectedTime = time);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  int _timeToMinutes(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));

    if (parts.length != 2) {
      throw FormatException('Invalid time format: $value');
    }

    final timeParts = parts[0].split(':');

    if (timeParts.length != 2) {
      throw FormatException('Invalid time format: $value');
    }

    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final period = parts[1].toUpperCase();

    if (hour < 1 ||
        hour > 12 ||
        minute < 0 ||
        minute > 59 ||
        (period != 'AM' && period != 'PM')) {
      throw FormatException('Invalid time format: $value');
    }

    if (period == 'PM' && hour != 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return hour * 60 + minute;
  }

  int _selectedTimeInMinutes() {
    return selectedTime!.hour * 60 + selectedTime!.minute;
  }

  String _dayName(DateTime date) {
    const dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return dayNames[date.weekday - 1];
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<bool> _validateWorkingHours() async {
    final date = selectedDate!;
    final time = selectedTime!;

    final selectedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (selectedDateTime.isBefore(DateTime.now())) {
      _showMessage(
        'Please select a future date and time.',
        isError: true,
      );
      return false;
    }

    try {
      final hours = await _workingHoursService
          .getWorkingHours(widget.service.ownerId);

      if (!mounted) return false;

      final selectedDay = _dayName(date);

      WorkingHoursModel? dayHours;

      for (final item in hours) {
        if (item.day.toLowerCase() == selectedDay.toLowerCase()) {
          dayHours = item;
          break;
        }
      }

      if (dayHours == null) {
        _showMessage(
          'Owner has not set working hours for $selectedDay.',
          isError: true,
        );
        return false;
      }

      if (!dayHours.isOpen) {
        _showMessage(
          'Salon is closed on $selectedDay.',
          isError: true,
        );
        return false;
      }

      final openingMinutes = _timeToMinutes(dayHours.openingTime);
      final closingMinutes = _timeToMinutes(dayHours.closingTime);
      final bookingMinutes = _selectedTimeInMinutes();

      final bookingEndMinutes =
          bookingMinutes + widget.service.duration;

      if (closingMinutes <= openingMinutes) {
        _showMessage(
          'Owner working hours are invalid. Please contact the salon.',
          isError: true,
        );
        return false;
      }

      if (bookingMinutes < openingMinutes) {
        _showMessage(
          'Please select a time after ${dayHours.openingTime}.',
          isError: true,
        );
        return false;
      }

      if (bookingEndMinutes > closingMinutes) {
        _showMessage(
          'This service must finish before ${dayHours.closingTime}.',
          isError: true,
        );
        return false;
      }

      return true;
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Could not check salon working hours. Please try again.',
          isError: true,
        );
      }

      return false;
    }
  }

  Future<void> _confirmBooking() async {
    if (selectedDate == null || selectedTime == null) {
      _showMessage(
        'Please select booking date and time.',
        isError: true,
      );
      return;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      _showMessage(
        'Please login first.',
        isError: true,
      );
      return;
    }

    // Get ViewModels before async operations.
    final bookingViewModel = context.read<BookingViewModel>();
    final authViewModel = context.read<AuthViewModel>();

    final customerName = authViewModel.profile?.name ?? 'Customer';

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final valid = await _validateWorkingHours();

    if (!mounted || !valid) return;

    final bookingTime = _formatTime(selectedTime!);

    final bookingDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
    );

    final success = await bookingViewModel.createBooking(
      customerId: firebaseUser.uid,
      customerName: customerName,
      serviceId: widget.service.id,
      serviceName: widget.service.name,
      ownerId: widget.service.ownerId,
      bookingDate: bookingDateTime,
      bookingTime: bookingTime,
      price: widget.service.price,
      duration: widget.service.duration,
    );

    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Booking submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      navigator.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bookingViewModel.error ??
                'معذرت! بکنگ مکمل نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں۔',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: yellow,
        title: const Text('Book Appointment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: const Color(0xFF171717),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Service',
                    style: TextStyle(
                      color: yellow,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    service.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    service.description,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Divider(height: 24, color: Colors.white24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Price: Rs. ${service.price.toStringAsFixed(0)}',
                        style: const TextStyle(color: yellow),
                      ),
                      Text(
                        'Duration: ${service.duration} min',
                        style: const TextStyle(color: yellow),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Choose Appointment Date',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _selectDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              selectedDate == null
                  ? 'Select Date'
                  : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: yellow,
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Choose Appointment Time',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _selectTime,
            icon: const Icon(Icons.access_time),
            label: Text(
              selectedTime == null
                  ? 'Select Time'
                  : _formatTime(selectedTime!),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: yellow,
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
          const SizedBox(height: 32),
          Consumer<BookingViewModel>(
            builder: (context, viewModel, child) {
              return SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: viewModel.isLoading ? null : _confirmBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: yellow,
                    foregroundColor: black,
                  ),
                  child: viewModel.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: black,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Confirm Booking',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
