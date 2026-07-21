class Trip {
  final String id;
  final String tripNumber;
  final String? title;
  final String? purpose;
  final String vehicleId;
  final String? vehiclePlate;
  final String driverId;
  final String? driverName;
  final String origin;
  final double? originLat;
  final double? originLng;
  final String destination;
  final double? destinationLat;
  final double? destinationLng;
  final DateTime scheduledStart;
  final DateTime? scheduledEnd;
  final DateTime? actualStart;
  final DateTime? actualEnd;
  final double estimatedDistanceKm;
  final double? actualDistanceKm;
  final double estimatedFuelLiters;
  final double? actualFuelLiters;
  final String status;
  final double? startOdometer;
  final double? endOdometer;
  final double estimatedCost;
  final double? actualCost;
  final String? notes;
  final DateTime createdAt;

  Trip({
    required this.id,
    required this.tripNumber,
    this.title,
    this.purpose,
    required this.vehicleId,
    this.vehiclePlate,
    required this.driverId,
    this.driverName,
    required this.origin,
    this.originLat,
    this.originLng,
    required this.destination,
    this.destinationLat,
    this.destinationLng,
    required this.scheduledStart,
    this.scheduledEnd,
    this.actualStart,
    this.actualEnd,
    this.estimatedDistanceKm = 0,
    this.actualDistanceKm,
    this.estimatedFuelLiters = 0,
    this.actualFuelLiters,
    this.status = 'pending',
    this.startOdometer,
    this.endOdometer,
    this.estimatedCost = 0,
    this.actualCost,
    this.notes,
    required this.createdAt,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      tripNumber: json['trip_number'],
      title: json['title'],
      purpose: json['purpose'],
      vehicleId: json['vehicle'],
      vehiclePlate: json['vehicle_plate'],
      driverId: json['driver'],
      driverName: json['driver_name'],
      origin: json['origin'],
      originLat: json['origin_lat']?.toDouble(),
      originLng: json['origin_lng']?.toDouble(),
      destination: json['destination'],
      destinationLat: json['destination_lat']?.toDouble(),
      destinationLng: json['destination_lng']?.toDouble(),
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
      startOdometer: json['start_odometer']?.toDouble(),
      endOdometer: json['end_odometer']?.toDouble(),
      estimatedCost: (json['estimated_cost'] ?? 0).toDouble(),
      actualCost: json['actual_cost']?.toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_number': tripNumber,
      'title': title,
      'purpose': purpose,
      'vehicle': vehicleId,
      'vehicle_plate': vehiclePlate,
      'driver': driverId,
      'driver_name': driverName,
      'origin': origin,
      'origin_lat': originLat,
      'origin_lng': originLng,
      'destination': destination,
      'destination_lat': destinationLat,
      'destination_lng': destinationLng,
      'scheduled_start': scheduledStart.toIso8601String(),
      'scheduled_end': scheduledEnd?.toIso8601String(),
      'actual_start': actualStart?.toIso8601String(),
      'actual_end': actualEnd?.toIso8601String(),
      'estimated_distance_km': estimatedDistanceKm,
      'actual_distance_km': actualDistanceKm,
      'estimated_fuel_liters': estimatedFuelLiters,
      'actual_fuel_liters': actualFuelLiters,
      'status': status,
      'start_odometer': startOdometer,
      'end_odometer': endOdometer,
      'estimated_cost': estimatedCost,
      'actual_cost': actualCost,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
