import '../../models/service_model.dart';
import '../core/database/database_helper.dart';

enum ServiceSortOption {
  featuredFirst,
  priceLowToHigh,
  priceHighToLow,
  alphabeticalAZ,
}

class ServiceRepository {
  final DatabaseHelper _dbHelper;

  ServiceRepository(this._dbHelper);

  Future<List<ServiceModel>> getAllServices({
    String searchQuery = '',
    String category = 'All',
    ServiceSortOption sortOption = ServiceSortOption.featuredFirst,
  }) async {
    final db = await _dbHelper.database;

    final whereClauses = <String>['is_active = 1'];
    final whereArgs = <Object?>[];

    if (category.isNotEmpty && category != 'All') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    final trimmed = searchQuery.trim();
    if (trimmed.isNotEmpty) {
      whereClauses.add(
          '(LOWER(name) LIKE ? OR LOWER(description) LIKE ? OR LOWER(category) LIKE ?)');
      final pattern = '%${trimmed.toLowerCase()}%';
      whereArgs.addAll([pattern, pattern, pattern]);
    }

    final String orderBy;
    switch (sortOption) {
      case ServiceSortOption.priceLowToHigh:
        orderBy = 'price ASC, name ASC';
        break;
      case ServiceSortOption.priceHighToLow:
        orderBy = 'price DESC, name ASC';
        break;
      case ServiceSortOption.alphabeticalAZ:
        orderBy = 'name ASC';
        break;
      case ServiceSortOption.featuredFirst:
        orderBy = 'is_featured DESC, is_popular DESC, id ASC';
        break;
    }

    final rows = await db.query(
      'services',
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: orderBy,
    );

    return rows.map(ServiceModel.fromMap).toList();
  }

  Future<ServiceModel?> getServiceById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'services',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ServiceModel.fromMap(rows.first);
  }

  Future<List<String>> getCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT category FROM services WHERE is_active = 1 ORDER BY category ASC',
    );
    return ['All', ...rows.map((r) => r['category'] as String)];
  }
}
