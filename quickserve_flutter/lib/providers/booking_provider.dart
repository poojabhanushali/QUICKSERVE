import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/database/database_helper.dart';
import '../core/utils/booking_reference_generator.dart';
import '../core/utils/date_utils.dart';
import '../models/booking_model.dart';
import '../models/service_model.dart';
import '../models/time_slot_model.dart';
import '../repositories/booking_repository.dart';
import '../repositories/time_slot_repository.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepository _bookingRepo;
  final TimeSlotRepository _slotRepo;
  final DatabaseHelper _dbHelper;

  BookingProvider(this._bookingRepo, this._slotRepo, this._dbHelper);

  // Booking history state
  List<BookingModel> _bookings = [];
  BookingModel? _nextUpcomingBooking;
  bool _isLoadingBookings = false;
  String? _errorMessage;

  // Draft booking wizard state
  ServiceModel? _selectedService;
  DateTime? _selectedDate;
  TimeSlotModel? _selectedSlot;
  String? _draftReference;
  String _notes = '';
  List<TimeSlotModel> _slotsForSelectedDate = [];
  bool _isLoadingSlots = false;
  bool _isSubmitting = false;

  List<BookingModel> get bookings => List.unmodifiable(_bookings);
  BookingModel? get nextUpcomingBooking => _nextUpcomingBooking;
  int get totalBookingsCount => _bookings.length;
  int get upcomingCount => _bookings.where((b) => b.isUpcoming).length;
  int get completedCount => _bookings.where((b) => b.isCompleted).length;
  int get cancelledCount => _bookings.where((b) => b.isCancelled).length;
  bool get isLoadingBookings => _isLoadingBookings;
  String? get errorMessage => _errorMessage;

  ServiceModel? get selectedService => _selectedService;
  DateTime? get selectedDate => _selectedDate;
  String? get selectedStorageDate => _selectedDate == null
      ? null
      : BookingDateUtils.toStorageDate(_selectedDate!);
  TimeSlotModel? get selectedSlot => _selectedSlot;
  String? get draftReference => _draftReference;
  String get notes => _notes;
  List<TimeSlotModel> get slotsForSelectedDate =>
      List.unmodifiable(_slotsForSelectedDate);
  bool get isLoadingSlots => _isLoadingSlots;
  bool get isSubmitting => _isSubmitting;

  List<BookingModel> bookingsByStatus(String tab) {
    if (tab == 'All') return bookings;
    return _bookings.where((b) => b.status == tab).toList(growable: false);
  }

  Future<void> loadBookings() async {
    _isLoadingBookings = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingRepo.getAllBookings();
      _nextUpcomingBooking = await _bookingRepo.getNextUpcomingBooking();
    } catch (e) {
      _errorMessage = 'Could not load bookings from local database: $e';
    } finally {
      _isLoadingBookings = false;
      notifyListeners();
    }
  }

  void startBookingForService(ServiceModel service) {
    _selectedService = service;
    _selectedDate = BookingDateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    _selectedSlot = null;
    _draftReference = BookingReferenceGenerator.generate();
    _notes = '';
    _slotsForSelectedDate = [];
    notifyListeners();
    loadSlotsForDate(_selectedDate!);
  }

  Future<void> selectDate(DateTime date) async {
    final normalized = BookingDateUtils.dateOnly(date);
    if (!BookingDateUtils.isValidBookingDate(normalized)) {
      throw const BookingValidationException(
        'Past dates cannot be selected. Choose today or a future date.',
      );
    }
    _selectedDate = normalized;
    _selectedSlot = null;
    notifyListeners();
    await loadSlotsForDate(normalized);
  }

  Future<void> loadSlotsForDate(DateTime date) async {
    _isLoadingSlots = true;
    notifyListeners();

    try {
      final storageDate = BookingDateUtils.toStorageDate(date);
      _slotsForSelectedDate = await _slotRepo.getSlotsForDate(storageDate);
      if (_selectedSlot != null) {
        final matching = _slotsForSelectedDate.where(
          (s) => s.id == _selectedSlot!.id && s.isAvailable,
        );
        if (matching.isEmpty) {
          _selectedSlot = null;
        }
      }
    } catch (e) {
      _errorMessage = 'Unable to load time slots: $e';
    } finally {
      _isLoadingSlots = false;
      notifyListeners();
    }
  }

  void selectTimeSlot(TimeSlotModel slot) {
    if (!slot.isAvailable) {
      throw const BookingValidationException(
        'This time slot is unavailable. Please select an open slot.',
      );
    }
    _selectedSlot = slot;
    _draftReference ??= BookingReferenceGenerator.generate();
    notifyListeners();
  }

  void updateNotes(String value) {
    _notes = value;
    notifyListeners();
  }

  void clearDraft() {
    _selectedService = null;
    _selectedDate = null;
    _selectedSlot = null;
    _draftReference = null;
    _notes = '';
    _slotsForSelectedDate = [];
    notifyListeners();
  }

  Future<BookingModel> confirmBooking() async {
    if (_selectedService == null) {
      throw const BookingValidationException('Please select a service first.');
    }
    if (_selectedDate == null) {
      throw const BookingValidationException('Please select a booking date.');
    }
    if (_selectedSlot == null) {
      throw const BookingValidationException('Please select a time slot.');
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final storageDate = BookingDateUtils.toStorageDate(_selectedDate!);
      final created = await _bookingRepo.createBooking(
        serviceId: _selectedService!.id,
        bookingDate: storageDate,
        timeSlotId: _selectedSlot!.id,
        preferredReference: _draftReference,
        notes: _notes,
      );

      // Immediately reload bookings and slot availability from SQLite
      await loadBookings();
      await loadSlotsForDate(_selectedDate!);
      return created;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<BookingModel> cancelBooking(int bookingId) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final updated = await _bookingRepo.cancelBooking(bookingId);
      await loadBookings();
      if (_selectedDate != null &&
          BookingDateUtils.toStorageDate(_selectedDate!) ==
              updated.bookingDate) {
        await loadSlotsForDate(_selectedDate!);
      }
      return updated;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<int> clearDemoData() async {
    final removed = await _dbHelper.clearDemoBookings();
    await loadBookings();
    if (_selectedDate != null) {
      await loadSlotsForDate(_selectedDate!);
    }
    return removed;
  }

  Future<void> resetDemoEnvironment() async {
    await _dbHelper.resetDemoEnvironment();
    await loadBookings();
    if (_selectedDate != null) {
      await loadSlotsForDate(_selectedDate!);
    }
  }

  Future<BookingModel?> getBookingById(int id) {
    return _bookingRepo.getBookingById(id);
  }

  String validateStepBeforeReview() {
    if (_selectedService == null) return 'Please select a service.';
    if (_selectedDate == null) return 'Please select a booking date.';
    final dateErr = BookingDateUtils.validateBookingDateString(
      BookingDateUtils.toStorageDate(_selectedDate!),
    );
    if (dateErr != null) return dateErr;
    if (_selectedSlot == null) return 'Please select an available time slot.';
    return '';
  }

  static List<String> get bookingTabLabels => const [
        'All',
        AppConstants.statusUpcoming,
        AppConstants.statusCompleted,
        AppConstants.statusCancelled,
      ];
}
