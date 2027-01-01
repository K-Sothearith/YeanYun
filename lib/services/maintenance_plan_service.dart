import '../models/maintenance_plan.dart';
import '../models/vehicle_aggregate.dart';
import 'garage_service.dart';

class MaintenancePlanService {
  final GarageService _garage;

  MaintenancePlanService({required this._garage});

  int addPlan({
    required int vehicleId,
    required String title,
    int? intervalDays,
    int? intervalKm,
    DateTime? dueAt,
    int? dueKm,
    String? notes,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty ||
        (intervalDays == null &&
            intervalKm == null &&
            dueAt == null &&
            dueKm == null) ||
        (intervalDays != null && intervalDays <= 0) ||
        (intervalKm != null && intervalKm <= 0) ||
        (dueKm != null && dueKm < 0)) {
      throw ArgumentError('Enter a title and valid date or mileage target.');
    }
    final now = DateTime.now();
    final data = _garage.getVehicle(vehicleId: vehicleId);
    final km = data.readings.last.odometerKm;
    final id = _garage.nextId();
    data.plans.add(
      MaintenancePlan(
        id: id,
        vehicleId: vehicleId,
        title: title,
        notes: notes,
        intervalDays: intervalDays,
        intervalKm: intervalKm,
        dueAt: dueAt ?? nextDate(date: now, days: intervalDays),
        dueKm: dueKm ?? (intervalKm == null ? null : (km + intervalKm)),
        createdAt: now,
      ),
    );
    return id;
  }

  static DateTime? nextDate({required DateTime date, required int? days}) {
    if (days == null) return null;
    return DateTime(date.year, date.month, date.day + days).toUtc();
  }

  DateTime _day({required DateTime date}) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  PlanStatus status({
    required MaintenancePlan plan,
    required int currentKm,
    DateTime? today,
  }) {
    final date = _day(date: today ?? DateTime.now());
    final due = plan.dueAt == null ? null : _day(date: plan.dueAt!);
    final km = plan.dueKm;
    if ((due != null && date.isAfter(due)) || (km != null && currentKm > km)) {
      return PlanStatus.overdue;
    }
    if (date == due || currentKm == km) return PlanStatus.due;
    return PlanStatus.upcoming;
  }

  Map<String, int> garageCounts({
    required List<VehicleAggregate> vehicles,
    DateTime? today,
  }) {
    final date = _day(date: today ?? DateTime.now());
    final end = DateTime(date.year, date.month, date.day + 30);
    int due = 0;
    int upcoming = 0;
    for (final vehicle in vehicles) {
      final km = vehicle.odometerReadings.last.odometerKm;
      bool needsAttention = false;
      bool dueSoon = false;
      for (final plan in vehicle.maintenancePlans) {
        if (status(plan: plan, currentKm: km, today: date) !=
            PlanStatus.upcoming) {
          needsAttention = true;
        } else if (plan.dueAt != null &&
            !_day(date: plan.dueAt!).isAfter(end)) {
          dueSoon = true;
        }
      }
      if (needsAttention) due++;
      if (dueSoon) upcoming++;
    }
    return {'total': vehicles.length, 'due': due, 'upcoming': upcoming};
  }
}
