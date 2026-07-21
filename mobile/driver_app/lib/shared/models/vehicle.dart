class Vehicle {
  final String id;
  final String plateNumber;
  final String make;
  final String model;
  final int year;
  final String? color;
  final String? category;
  final String fuelType;
  final String status;
  final int capacity;
  final double odometer;
  final String? assignedDriverId;
  final double? lastKnownLat;
  final double? lastKnownLng;
  final DateTime? lastUpdated;
  final String? photo;

  Vehicle({
    required this.id,
    required this.plateNumber,
    required this.make,
    required this.model,
    required this.year,
    this.color,
    this.category,
    this.fuelType = 'diesel',
    this.status = 'active',
    this.capacity = 5,
    this.odometer = 0,
    this.assignedDriverId,
    this.lastKnownLat,
    this.lastKnownLng,
    this.lastUpdated,
    this.photo,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      plateNumber: json['plate_number'],
      make: json['make'],
      model: json['model'],
      year: json['year'],
      color: json['color'],
      category: json['category'],
      fuelType: json['fuel_type'] ?? 'diesel',
      status: json['status'] ?? 'active',
      capacity: json['capacity'] ?? 5,
      odometer: (json['odometer'] ?? 0).toDouble(),
      assignedDriverId: json['assigned_driver'],
      lastKnownLat: json['last_known_lat']?.toDouble(),
      lastKnownLng: json['last_known_lng']?.toDouble(),
      lastUpdated: json['last_updated'] != null 
          ? DateTime.parse(json['last_updated']) 
          : null,
      photo: json['photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plate_number': plateNumber,
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'category': category,
      'fuel_type': fuelType,
      'status': status,
      'capacity': capacity,
      'odometer': odometer,
      'assigned_driver': assignedDriverId,
      'last_known_lat': lastKnownLat,
      'last_known_lng': lastKnownLng,
      'last_updated': lastUpdated?.toIso8601String(),
      'photo': photo,
    };
  }
}
