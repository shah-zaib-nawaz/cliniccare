class DoctorScheduleModel {
  final String scheduleId;
  final String doctorId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String? breakStart;
  final String? breakEnd;
  final int slotDuration;
  final bool isAvailable;

  const DoctorScheduleModel({
    required this.scheduleId,
    required this.doctorId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.breakStart,
    this.breakEnd,
    this.slotDuration = 30,
    this.isAvailable = true,
  });

  factory DoctorScheduleModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorScheduleModel(
      scheduleId: map['scheduleId'] as String? ?? id,
      doctorId: map['doctorId'] as String? ?? '',
      dayOfWeek: map['dayOfWeek'] as String? ?? 'Monday',
      startTime: map['startTime'] as String? ?? '09:00',
      endTime: map['endTime'] as String? ?? '17:00',
      breakStart: map['breakStart'] as String?,
      breakEnd: map['breakEnd'] as String?,
      slotDuration: (map['slotDuration'] as num?)?.toInt() ?? 30,
      isAvailable: map['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'scheduleId': scheduleId,
      'doctorId': doctorId,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'breakStart': breakStart,
      'breakEnd': breakEnd,
      'slotDuration': slotDuration,
      'isAvailable': isAvailable,
    };
  }

  DoctorScheduleModel copyWith({
    String? startTime,
    String? endTime,
    String? breakStart,
    String? breakEnd,
    int? slotDuration,
    bool? isAvailable,
  }) {
    return DoctorScheduleModel(
      scheduleId: scheduleId,
      doctorId: doctorId,
      dayOfWeek: dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      breakStart: breakStart ?? this.breakStart,
      breakEnd: breakEnd ?? this.breakEnd,
      slotDuration: slotDuration ?? this.slotDuration,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
