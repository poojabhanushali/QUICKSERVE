import 'package:flutter/foundation.dart';

import '../models/service_model.dart';
import '../repositories/service_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRepository _repository;

  ServiceProvider(this._repository);

  List<ServiceModel> _allServices = [];
  List<ServiceModel> _filteredServices = [];
  List<String> _categories = ['All'];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ServiceSortOption _sortOption = ServiceSortOption.featuredFirst;
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceModel> get allServices => List.unmodifiable(_allServices);
  List<ServiceModel> get filteredServices =>
      List.unmodifiable(_filteredServices);
  List<ServiceModel> get featuredServices =>
      _allServices.where((s) => s.isFeatured).toList(growable: false);
  List<ServiceModel> get popularServices =>
      _allServices.where((s) => s.isPopular).toList(growable: false);
  List<String> get categories => List.unmodifiable(_categories);
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ServiceSortOption get sortOption => _sortOption;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allServices = await _repository.getAllServices();
      _categories = await _repository.getCategories();
      await _applyFilters();
    } catch (e) {
      _errorMessage = 'Failed to load services from local storage: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> setCategory(String category) async {
    _selectedCategory = category;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> setSortOption(ServiceSortOption option) async {
    _sortOption = option;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _selectedCategory = 'All';
    _sortOption = ServiceSortOption.featuredFirst;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> _applyFilters() async {
    _filteredServices = await _repository.getAllServices(
      searchQuery: _searchQuery,
      category: _selectedCategory,
      sortOption: _sortOption,
    );
  }

  Future<ServiceModel?> getServiceById(int id) {
    return _repository.getServiceById(id);
  }
}
