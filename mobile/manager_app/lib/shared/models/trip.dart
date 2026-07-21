class Trip {
  final String id;
  final String tripNumber;
  final String? title;
  final String vehicleId;
  final String? vehiclePlate;
  final String driverId;
  final String? driverName;
  final String origin;
  final String destination;
  final DateTime scheduledStart;
  final DateTime? scheduledEnd;
  final DateTime? actualStart;
  final DateTime? actualEnd;
  final double estimatedDistanceKm;
  final double? actualDistanceKm;
  final double estimatedFuelLiters;
  final double? actualFuelLiters;
  final String status;
  final double estimatedCost;
  final double? actualCost;
  final DateTime createdAt;

  Trip({
    required this.id,
    required this.tripNumber,
    this.title,
    required this.vehicleId,
    this.vehiclePlate,
    required this.driverId,
    this.driverName,
    required this.origin,
    required this.destination,
    required this.scheduledStart,
    this.scheduledEnd,
    this.actualStart,
    this.actualEnd,
    this.estimatedDistanceKm = 0,
    this.actualDistanceKm,
    this.estimatedFuelLiters = 0,
    this.actualFuelLiters,
    this.status = 'pending',
    this.estimatedCost = 0,
    this.actualCost,
    required this.createdAt,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      tripNumber: json['trip_number'],
      title: json['title'],
      vehicleId: json['vehicle'],
      vehiclePlate: json['vehicle_plate'],
      driverId: json['driver'],
      driverName: json['driver_name'],
      origin: json['origin'],
      destination: json['destination'],
      scheduledStart: DateTime.parse(json['scheduled_start']),
      scheduledEnd: json['scheduled_end'] != null 
          ? DateTime.parse(json['scheduled_end']) 
          : null,
      actualStart: json['actual_start'] != null 
          ? DateTime.parse(json['actual_start']) 
          : null,
      actualEnd: json['actual_end'] != null 
          ? DateTime.parse(json['actual_end']) 
          : null,
      estimatedDistanceKm: (json['estimated_distance_km'] ?? 0).toDouble(),
      actualDistanceKm: json['actual_distance_km']?.toDouble(),
      estimatedFuelLiters: (json['estimated_fuel_liters'] ?? 0).toDouble(),
      actualFuelLiters: json['actual_fuel_liters']?.toDouble(),
      status: json['status'] ?? 'pending',
      estimatedCost: (json['estimated_cost'] ?? 0).toDouble(),
      actualCost: json['actual_cost']?.toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
