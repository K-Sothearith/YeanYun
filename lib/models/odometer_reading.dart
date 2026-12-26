class OdometerReading {
  final int _id;
  final int _vehicleId;
  final int odometerKm;
  String? notes;
  final DateTime recordedAt;

  OdometerReading({
    required this._id,
    required this._vehicleId,
    required this.odometerKm,
    this.notes,
    required DateTime recordedAt,
  }) : recordedAt = recordedAt.toUtc();

  int get readingId => _id;
  int get vehicleId => _vehicleId;
}