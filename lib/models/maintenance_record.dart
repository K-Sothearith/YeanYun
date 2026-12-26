class MaintenanceRecord {
  final int _id;
  final int _vehicleId;
  final int? maintenancePlanId;
  final DateTime performedAt;
  String title;
  int cost;
  String? notes;
  DateTime? createdAt;

  MaintenanceRecord({
    required this._id,
    required this._vehicleId,
    this.maintenancePlanId,
    required DateTime performedAt,
    required this.title,
    required this.cost,
    this.notes,
    DateTime? createdAt,
  }) : performedAt = performedAt.toUtc(),
       createdAt = createdAt?.toUtc();

  int get maintenanceRecordId => _id;
  int get vehicleId => _vehicleId;
}