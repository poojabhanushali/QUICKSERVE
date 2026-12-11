import '../../models/time_slot_model.dart';
import '../core/constants/app_constants.dart';
import '../core/database/database_helper.dart';

class TimeSlotRepository {
  final DatabaseHelper _dbHelper;

  TimeSlotRepository(this._dbHelper);

  /// Fetches all active time slots and computes dynamic availability for [bookingDate]
  /// by checking existing Upcoming bookings in SQLite.
  Future<List<TimeSlotModel>> getSlotsForDate(String bookingDate) async {
    final db = await _dbHelper.database;

    final rows = await db.rawQuery('''
      SELECT
        ts.id,
        ts.start_time,
        ts.end_time,
        ts.sort_order,
        ts.is_active,
        CASE
          WHEN EXISTS (
            SELECT 1 FROM bookings b
            WHERE b.time_slot_id = ts.id
              AND b.booking_date = ?
              AND b.status = ?
          ) THEN 0
          ELSE 1
        END AS is_available
      FROM time_slots ts
      WHERE ts.is_active = 1
      ORDER BY ts.sort_order ASC
    ''', [bookingDate, AppConstants.statusUpcoming]);

    return rows.map((row) {
      return TimeSlotModel.fromMap(
        row,
        isAvailable: (row['is_available'] as int? ?? 1) == 1,
      );
    }).toList();
  }

  Future<TimeSlotModel?> getSlotById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'time_slots',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TimeSlotModel.fromMap(rows.first);
  }
}
