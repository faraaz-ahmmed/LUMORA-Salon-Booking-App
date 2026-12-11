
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
  State<WorkingHoursView> createState() =>
      _WorkingHoursViewState();
}

class _WorkingHoursViewState extends State<WorkingHoursView> {
  static const Color black = Color(0xFF080808);
  static const Color yellow = Color(0xFFFFD700);
  static const Color darkCard = Color(0xFF171717);

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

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

  Future<String?> _pickTime(String initialTime) async {
    final parsedTime = _parseTime(initialTime);

    final selected = await showTimePicker(
      context: context,
      initialTime: parsedTime,
    );

    if (selected == null) return null;

    return _formatTime(selected);
  }

  TimeOfDay _parseTime(String value) {
    try {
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
    } catch (_) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0
        ? 12
        : time.hourOfPeriod;

    final minute = time.minute.toString().padLeft(2, '0');

    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  Future<void> _selectOpeningTime(
    int index,
    WorkingHoursModel day,
    WorkingHoursViewModel vm,
  ) async {
    final result = await _pickTime(day.openingTime);

    if (!mounted || result == null) return;

    vm.updateDay(
      index,
      WorkingHoursModel(
        day: day.day,
        isOpen: day.isOpen,
        openingTime: result,
        closingTime: day.closingTime,
      ),
    );
  }

  Future<void> _selectClosingTime(
    int index,
    WorkingHoursModel day,
    WorkingHoursViewModel vm,
  ) async {
    final result = await _pickTime(day.closingTime);

    if (!mounted || result == null) return;

    vm.updateDay(
      index,
      WorkingHoursModel(
        day: day.day,
        isOpen: day.isOpen,
        openingTime: day.openingTime,
        closingTime: result,
      ),
    );
  }

  void _toggleDay(
    int index,
    WorkingHoursModel day,
    WorkingHoursViewModel vm,
    bool value,
  ) {
    vm.updateDay(
      index,
      WorkingHoursModel(
        day: day.day,
        isOpen: value,
        openingTime: day.openingTime,
        closingTime: day.closingTime,
      ),
    );
  }

  Future<void> _saveWorkingHours(
    WorkingHoursViewModel vm,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await vm.saveWorkingHours(widget.ownerId);

      if (!mounted) return;

      if (vm.errorMessage != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(vm.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Working hours saved successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to save working hours: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WorkingHoursViewModel>();

    return Scaffold(
      backgroundColor: black,

      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: yellow,
        title: const Text(
          'Working Hours',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: vm.loading
          ? const Center(
              child: CircularProgressIndicator(
                color: yellow,
              ),
            )
          : vm.errorMessage != null && vm.hours.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      vm.errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Text(
                            'Set Your Salon Schedule',
                            style: TextStyle(
                              color: yellow,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Choose opening and closing times '
                            'for each day.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 20),

                          ...List.generate(
                            vm.hours.length,
                            (index) {
                              final day = vm.hours[index];

                              return _buildDayCard(
                                day: day,
                                index: index,
                                vm: vm,
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: darkCard,
                        border: Border(
                          top: BorderSide(
                            color: Colors.white12,
                          ),
                        ),
                      ),
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: vm.saving
                              ? null
                              : () => _saveWorkingHours(vm),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: yellow,
                            foregroundColor: black,
                            disabledBackgroundColor:
                                Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),
                          child: vm.saving
                              ? const SizedBox(
                                  height: 23,
                                  width: 23,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: black,
                                  ),
                                )
                              : const Text(
                                  'SAVE WORKING HOURS',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildDayCard({
    required WorkingHoursModel day,
    required int index,
    required WorkingHoursViewModel vm,
  }) {
    return Card(
      color: darkCard,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: day.isOpen
              ? yellow.withValues(alpha: 0.4)
              : Colors.white12,
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    day.day,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  day.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(
                    color: day.isOpen
                        ? yellow
                        : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Switch(
                  value: day.isOpen,
                  activeThumbColor: yellow,
                  onChanged: (value) {
                    _toggleDay(index, day, vm, value);
                  },
                ),
              ],
            ),

            if (day.isOpen) ...[
              const Divider(
                color: Colors.white12,
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: _timeButton(
                      label: 'Opening Time',
                      time: day.openingTime,
                      onTap: () => _selectOpeningTime(
                        index,
                        day,
                        vm,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _timeButton(
                      label: 'Closing Time',
                      time: day.closingTime,
                      onTap: () => _selectClosingTime(
                        index,
                        day,
                        vm,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 8),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Salon closed on this day',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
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
                color: Colors.white60,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 7),

            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: yellow,
                  size: 16,
                ),

                const SizedBox(width: 6),

                Flexible(
                  child: Text(
                    time,
                    style: const TextStyle(
                      color: yellow,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
