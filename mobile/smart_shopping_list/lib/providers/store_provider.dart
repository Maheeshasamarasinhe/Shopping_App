import 'package:flutter/material.dart';
import 'package:smart_shopping_list/models/store.dart';
import 'package:smart_shopping_list/services/database_helper.dart';
import 'package:smart_shopping_list/services/location_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

class StoreProvider extends ChangeNotifier {
  List<Store> _stores = [];
  List<Store> _nearbyStores = [];
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;

  List<Store> get stores => _stores;
  List<Store> get nearbyStores => _nearbyStores;
  List<Store> get favoriteStores => _stores.where((s) => s.isFavorite).toList();
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadStores() async {
    _isLoading = true;
    notifyListeners();

    try {
      _stores = await DatabaseHelper.instance.getStores();
      await updateCurrentLocation();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load stores: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCurrentLocation() async {
    try {
      _currentPosition = await LocationService.instance.getCurrentPosition();
      if (_currentPosition != null) {
        _calculateNearbyStores();
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to get location: $e';
      notifyListeners();
    }
  }

  void _calculateNearbyStores() {
    if (_currentPosition == null) return;

    _nearbyStores = _stores.where((store) {
      final distance = LocationService.instance.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        store.latitude,
        store.longitude,
      );
      return distance <= 5000; // 5km radius
    }).toList();

    // Sort by distance
    _nearbyStores.sort((a, b) {
      final distanceA = LocationService.instance.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        a.latitude,
        a.longitude,
      );
      final distanceB = LocationService.instance.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        b.latitude,
        b.longitude,
      );
      return distanceA.compareTo(distanceB);
    });
  }

  double? getDistanceToStore(Store store) {
    if (_currentPosition == null) return null;
    return LocationService.instance.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      store.latitude,
      store.longitude,
    );
  }

  String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  Future<Store?> addStore({
    required String name,
    required double latitude,
    required double longitude,
    String? address,
    String? phone,
    bool isFavorite = false,
    double radiusMeters = 500,
  }) async {
    try {
      final store = Store(
        id: const Uuid().v4(),
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        phone: phone,
        isFavorite: isFavorite,
        radiusMeters: radiusMeters,
      );

      await DatabaseHelper.instance.insertStore(store);
      _stores.add(store);
      _calculateNearbyStores();
      notifyListeners();
      return store;
    } catch (e) {
      _error = 'Failed to add store: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> updateStore(Store store) async {
    try {
      await DatabaseHelper.instance.updateStore(store);
      final index = _stores.indexWhere((s) => s.id == store.id);
      if (index != -1) {
        _stores[index] = store;
      }
      _calculateNearbyStores();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update store: $e';
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String storeId) async {
    try {
      final index = _stores.indexWhere((s) => s.id == storeId);
      if (index != -1) {
        final store = _stores[index];
        final updated = store.copyWith(isFavorite: !store.isFavorite);
        await updateStore(updated);
      }
    } catch (e) {
      _error = 'Failed to toggle favorite: $e';
      notifyListeners();
    }
  }

  Future<void> deleteStore(String storeId) async {
    try {
      await DatabaseHelper.instance.deleteStore(storeId);
      _stores.removeWhere((s) => s.id == storeId);
      _calculateNearbyStores();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete store: $e';
      notifyListeners();
    }
  }

  Future<void> startLocationMonitoring(int activeItemCount) async {
    await LocationService.instance.startMonitoring(favoriteStores, activeItemCount);
  }

  void stopLocationMonitoring() {
    LocationService.instance.stopMonitoring();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
