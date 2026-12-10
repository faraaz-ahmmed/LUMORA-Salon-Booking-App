
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/working_hours_model.dart';
import '../../viewmodels/working_hours_viewmodel.dart';

class WorkingHoursView extends StatefulWidget {
  final String ownerId;

  const WorkingHoursView({
    super.key,
    required this.ownerId,
  });

  @override
  State<WorkingHoursView> createState() => _WorkingHoursViewState();
}

class _WorkingHoursViewState extends State<WorkingHoursView> {
  static const Color black = Color(0xFF080808);
  static const Color yellow = Color(0xFFFFD700);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context
          .read<WorkingHoursViewModel>()
          .loadWorkingHours(widget.ownerId);
    });
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(' ');
    final timeParts = parts[0].split(':');

    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    if (parts.length > 1) {
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  Future<void> _selectTime({
    required int index,
    required bool isOpening,
    required WorkingHoursViewModel viewModel,
  }) async {
    final currentDay = viewModel.hours[index];

    final initialTime = _parseTime(
      isOpening
          ? currentDay.openingTime
          : currentDay.closingTime,
    );

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: yellow,
              surface: Color(0xFF171717),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime == null || !mounted) return;

    final updatedDay = WorkingHoursModel(
      day: currentDay.day,
      isOpen: currentDay.isOpen,
      openingTime: isOpening
          ? _formatTime(selectedTime)
          : currentDay.openingTime,
      closingTime: isOpening
          ? currentDay.closingTime
          : _formatTime(selectedTime),
    );

    viewModel.updateDay(index, updatedDay);
  }

  Future<void> _saveHours(
    WorkingHoursViewModel viewModel,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    final success = await viewModel.saveWorkingHours(
      widget.ownerId,
    );

    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Working hours saved successfully!'
              : viewModel.errorMessage ?? 'Unable to save working hours.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: yellow,
        title: const Text(
          'Working Hours',
          style: TextStyle(
            color: yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<WorkingHoursViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.loading) {
            return const Center(
              child: CircularProgressIndicator(
                color: yellow,
              ),
            );
          }

          if (viewModel.errorMessage != null &&
              viewModel.hours.isEmpty) {
            return Center(
              child: Text(
                viewModel.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Set your salon opening and closing times for each day.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: viewModel.hours.length,
                  itemBuilder: (context, index) {
                    final day = viewModel.hours[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: yellow.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  day.day,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Text(
                                'Open',
                                style: TextStyle(
                                  color: Colors.white70,
                                ),
                              ),
                              Switch(
                                value: day.isOpen,
                                activeThumbColor: yellow,
                                onChanged: (value) {
                                  viewModel.updateDay(
                                    index,
                                    WorkingHoursModel(
                                      day: day.day,
                                      isOpen: value,
                                      openingTime: day.openingTime,
                                      closingTime: day.closingTime,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),

                          if (day.isOpen) ...[
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: _timeButton(
                                    label: 'Opening Time',
                                    time: day.openingTime,
                                    onTap: () => _selectTime(
                                      index: index,
                                      isOpening: true,
                                      viewModel: viewModel,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: _timeButton(
                                    label: 'Closing Time',
                                    time: day.closingTime,
                                    onTap: () => _selectTime(
                                      index: index,
                                      isOpening: false,
                                      viewModel: viewModel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Closed',
                                style: TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: viewModel.saving
                        ? null
                        : () => _saveHours(viewModel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: yellow,
                      foregroundColor: black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: viewModel.saving
                        ? const CircularProgressIndicator(
                            color: black,
                          )
                        : const Text(
                            'Save Working Hours',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _timeButton({
    required String label,
    required String time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: yellow.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              time,
              style: const TextStyle(
                color: yellow,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
