import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:smart_shopping_list/models/store.dart';
import 'package:smart_shopping_list/services/notification_service.dart';

class LocationService {
  static final LocationService instance = LocationService._init();
  StreamSubscription<Position>? _positionSubscription;
  List<Store> _monitoredStores = [];
  int _activeItemCount = 0;

  LocationService._init();

  Future<bool> checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<Position?> getCurrentPosition() async {
    final hasPermission = await checkPermission();
    if (!hasPermission) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  Future<void> startMonitoring(List<Store> stores, int activeItemCount) async {
    final hasPermission = await checkPermission();
    if (!hasPermission) return;

    _monitoredStores = stores;
    _activeItemCount = activeItemCount;

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 100, // Update every 100 meters
      ),
    ).listen(_onPositionUpdate);
  }

  void _onPositionUpdate(Position position) {
    for (var store in _monitoredStores) {
      final distance = calculateDistance(
        position.latitude,
        position.longitude,
        store.latitude,
        store.longitude,
      );

      if (distance <= (store.radiusMeters ?? 500)) {
        // User is near the store
        if (_activeItemCount > 0) {
          NotificationService.instance.showLocationReminder(
            storeName: store.name,
            itemCount: _activeItemCount,
          );
        }
        break; // Only show one notification
      }
    }
  }

  void updateActiveItemCount(int count) {
    _activeItemCount = count;
  }

  void stopMonitoring() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }
}
