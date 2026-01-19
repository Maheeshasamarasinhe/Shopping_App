class Store {
  final String id;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final String? phone;
  final bool isFavorite;
  final double? radiusMeters;

  Store({
    required this.id,
    required this.name,
    this.address,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.isFavorite = false,
    this.radiusMeters = 500,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'is_favorite': isFavorite ? 1 : 0,
      'radius_meters': radiusMeters,
    };
  }

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String?,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      phone: map['phone'] as String?,
      isFavorite: (map['is_favorite'] as int?) == 1,
      radiusMeters: (map['radius_meters'] as num?)?.toDouble() ?? 500,
    );
  }

  Store copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    bool? isFavorite,
    double? radiusMeters,
  }) {
    return Store(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      isFavorite: isFavorite ?? this.isFavorite,
      radiusMeters: radiusMeters ?? this.radiusMeters,
    );
  }
}
