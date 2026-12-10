
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/working_hours_model.dart';
import '../services/working_hours_service.dart';

class WorkingHoursViewModel extends ChangeNotifier {
  WorkingHoursViewModel(this._service);

  final WorkingHoursService _service;

  StreamSubscription<List<WorkingHoursModel>>? _subscription;

  List<WorkingHoursModel> hours = [];

  bool loading = false;
  bool saving = false;
  String? errorMessage;

  final List<WorkingHoursModel> defaultHours = const [
    WorkingHoursModel(
      day: 'Monday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Tuesday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Wednesday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Thursday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Friday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Saturday',
      isOpen: true,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
    WorkingHoursModel(
      day: 'Sunday',
      isOpen: false,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
    ),
  ];

  void loadWorkingHours(String ownerId) {
    _subscription?.cancel();

    loading = true;
    errorMessage = null;
    notifyListeners();

    _subscription = _service.watchWorkingHours(ownerId).listen(
      (savedHours) {
        if (savedHours.isEmpty) {
          hours = List.from(defaultHours);
        } else {
          hours = defaultHours.map((defaultDay) {
            return savedHours.firstWhere(
              (savedDay) => savedDay.day == defaultDay.day,
              orElse: () => defaultDay,
            );
          }).toList();
        }

        loading = false;
        notifyListeners();
      },
      onError: (error) {
        loading = false;
        errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  void updateDay(int index, WorkingHoursModel updatedDay) {
    hours[index] = updatedDay;
    notifyListeners();
  }

  Future<bool> saveWorkingHours(String ownerId) async {
    try {
      saving = true;
      errorMessage = null;
      notifyListeners();

      await _service.saveWorkingHours(
        ownerId: ownerId,
        hours: hours,
      );

      saving = false;
      notifyListeners();
      return true;
    } catch (error) {
      saving = false;
      errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
