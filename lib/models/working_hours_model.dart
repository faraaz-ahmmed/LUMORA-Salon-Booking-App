
class WorkingHoursModel {
  final String day;
  final bool isOpen;
  final String openingTime;
  final String closingTime;

  const WorkingHoursModel({
    required this.day,
    required this.isOpen,
    required this.openingTime,
    required this.closingTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'isOpen': isOpen,
      'openingTime': openingTime,
      'closingTime': closingTime,
    };
  }

  factory WorkingHoursModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return WorkingHoursModel(
      day: map['day'] ?? '',
      isOpen: map['isOpen'] ?? false,
      openingTime: map['openingTime'] ?? '09:00 AM',
      closingTime: map['closingTime'] ?? '08:00 PM',
    );
  }
}
