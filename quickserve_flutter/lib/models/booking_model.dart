import '../core/constants/app_constants.dart';

class BookingModel {
  final int? id;
  final String bookingReference;
  final int serviceId;
  final String serviceNameSnapshot;
  final String bookingDate;
  final int timeSlotId;
  final String startTimeSnapshot;
  final String endTimeSnapshot;
  final int priceSnapshot;
  final int durationSnapshot;
  final String status;
  final String? notes;
  final bool isDemo;
  final String createdAt;
  final String updatedAt;
  final String? cancelledAt;

  const BookingModel({
    this.id,
    required this.bookingReference,
    required this.serviceId,
    required this.serviceNameSnapshot,
    required this.bookingDate,
    required this.timeSlotId,
    required this.startTimeSnapshot,
    required this.endTimeSnapshot,
    required this.priceSnapshot,
    required this.durationSnapshot,
    required this.status,
    this.notes,
    this.isDemo = false,
    required this.createdAt,
    required this.updatedAt,
    this.cancelledAt,
  });

  String get timeSlotLabel => '$startTimeSnapshot – $endTimeSnapshot';

  bool get isUpcoming => status == AppConstants.statusUpcoming;
  bool get isCompleted => status == AppConstants.statusCompleted;
  bool get isCancelled => status == AppConstants.statusCancelled;
  bool get canCancel => isUpcoming;

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] as int?,
      bookingReference: map['booking_reference'] as String,
      serviceId: map['service_id'] as int,
      serviceNameSnapshot: map['service_name_snapshot'] as String,
      bookingDate: map['booking_date'] as String,
      timeSlotId: map['time_slot_id'] as int,
      startTimeSnapshot: map['start_time_snapshot'] as String,
      endTimeSnapshot: map['end_time_snapshot'] as String,
      priceSnapshot: map['price_snapshot'] as int,
      durationSnapshot: map['duration_snapshot'] as int,
      status: map['status'] as String,
      notes: map['notes'] as String?,
      isDemo: (map['is_demo'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      cancelledAt: map['cancelled_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'booking_reference': bookingReference,
      'service_id': serviceId,
      'service_name_snapshot': serviceNameSnapshot,
      'booking_date': bookingDate,
      'time_slot_id': timeSlotId,
      'start_time_snapshot': startTimeSnapshot,
      'end_time_snapshot': endTimeSnapshot,
      'price_snapshot': priceSnapshot,
      'duration_snapshot': durationSnapshot,
      'status': status,
      'notes': notes,
      'is_demo': isDemo ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'cancelled_at': cancelledAt,
    };
  }

  BookingModel copyWith({
    int? id,
    String? bookingReference,
    int? serviceId,
    String? serviceNameSnapshot,
    String? bookingDate,
    int? timeSlotId,
    String? startTimeSnapshot,
    String? endTimeSnapshot,
    int? priceSnapshot,
    int? durationSnapshot,
    String? status,
    String? notes,
    bool? isDemo,
    String? createdAt,
    String? updatedAt,
    String? cancelledAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      bookingReference: bookingReference ?? this.bookingReference,
      serviceId: serviceId ?? this.serviceId,
      serviceNameSnapshot: serviceNameSnapshot ?? this.serviceNameSnapshot,
      bookingDate: bookingDate ?? this.bookingDate,
      timeSlotId: timeSlotId ?? this.timeSlotId,
      startTimeSnapshot: startTimeSnapshot ?? this.startTimeSnapshot,
      endTimeSnapshot: endTimeSnapshot ?? this.endTimeSnapshot,
      priceSnapshot: priceSnapshot ?? this.priceSnapshot,
      durationSnapshot: durationSnapshot ?? this.durationSnapshot,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }
}
