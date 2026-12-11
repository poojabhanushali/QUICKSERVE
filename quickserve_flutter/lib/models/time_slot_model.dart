class TimeSlotModel {
  final int id;
  final String startTime;
  final String endTime;
  final int sortOrder;
  final bool isActive;
  final bool isAvailable;

  const TimeSlotModel({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.sortOrder,
    this.isActive = true,
    this.isAvailable = true,
  });

  String get displayLabel => '$startTime – $endTime';

  factory TimeSlotModel.fromMap(
    Map<String, dynamic> map, {
    bool isAvailable = true,
  }) {
    return TimeSlotModel(
      id: map['id'] as int,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      sortOrder: map['sort_order'] as int? ?? 0,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      isAvailable: isAvailable,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'start_time': startTime,
      'end_time': endTime,
      'sort_order': sortOrder,
      'is_active': isActive ? 1 : 0,
    };
  }

  TimeSlotModel copyWith({
    int? id,
    String? startTime,
    String? endTime,
    int? sortOrder,
    bool? isActive,
    bool? isAvailable,
  }) {
    return TimeSlotModel(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
