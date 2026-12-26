enum PlanStatus { upcoming, due, overdue }

class MaintenancePlan {
  final int _id;
  final int _vehicleId;
  String title;
  int? intervalKm;
  int? intervalDays;
  DateTime? lastCompletedAt;
  int? lastCompletedKm;
  DateTime? dueAt;
  int? dueKm;
  String? notes;
  final DateTime createdAt;

  MaintenancePlan({
    required this._id,
    required this._vehicleId,
    required this.title,
    this.intervalKm,
    this.intervalDays,
    DateTime? lastCompletedAt,
    this.lastCompletedKm,
    DateTime? dueAt,
    this.dueKm,
    this.notes,
    required DateTime createdAt
  }) : lastCompletedAt = lastCompletedAt?.toUtc(),
       dueAt = dueAt?.toUtc(),
       createdAt = createdAt.toUtc();

  int get maintenancePlanId => _id;
  int get vehicleId => _vehicleId;
}
