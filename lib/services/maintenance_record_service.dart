import '../models/maintenance_record.dart';
import '../models/vehicle_aggregate.dart';
import 'garage_service.dart';
import 'maintenance_plan_service.dart';

class MaintenanceRecordService {
  final GarageService _garage;

  MaintenanceRecordService({required this._garage});

  int logMaintenance({
    required int vehicleId,
    required int planId,
    required int cost,
    String? notes,
  }) {
    if (cost < 0) throw ArgumentError('Cost cannot be negative.');
    final data = _garage.getVehicle(vehicleId: vehicleId);
    final plan = data.plans.firstWhere(
      (plan) => plan.maintenancePlanId == planId,
      orElse: () => throw ArgumentError('Unknown active plan $planId'),
    );
    final km = data.readings.last.odometerKm;
    final now = DateTime.now();
    final nextDate = MaintenancePlanService.nextDate(
      date: now,
      days: plan.intervalDays,
    );
    final interval = plan.intervalKm;
    final id = _garage.nextId();
    data.records.add(
      MaintenanceRecord(
        id: id,
        vehicleId: vehicleId,
        maintenancePlanId: planId,
        title: plan.title,
        cost: cost,
        performedAt: now,
        createdAt: now,
        notes: notes,
      ),
    );
    plan.lastCompletedAt = now.toUtc();
    plan.lastCompletedKm = km;
    plan.dueAt = nextDate;
    plan.dueKm = interval == null ? null : (km + interval);
    if (plan.dueAt == null && plan.dueKm == null) {
      data.plans.remove(plan);
    }
    return id;
  }

  int addUnscheduledRecord({
    required int vehicleId,
    required String title,
    required int cost,
    String? notes,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || cost < 0) {
      throw ArgumentError('Enter a title and non-negative cost.');
    }
    final data = _garage.getVehicle(vehicleId: vehicleId);
    final now = DateTime.now();
    final id = _garage.nextId();
    data.records.add(
      MaintenanceRecord(
        id: id,
        vehicleId: vehicleId,
        title: trimmedTitle,
        cost: cost,
        performedAt: now,
        createdAt: now,
        notes: notes,
      ),
    );
    return id;
  }

  List<MaintenanceRecord> history({
    required List<VehicleAggregate> vehicles,
    int? vehicleId,
    DateTime? month,
    String search = '',
  }) {
    final records = <MaintenanceRecord>[];
    final query = search.toLowerCase();
    for (final item in vehicles) {
      if (vehicleId != null && item.vehicle.vehicleId != vehicleId) continue;
      for (final record in item.maintenanceRecords) {
        final date = record.performedAt.toLocal();
        if (month != null &&
            (date.year != month.year || date.month != month.month)) {
          continue;
        }
        if (item.vehicle.model.toLowerCase().contains(query) ||
            record.title.toLowerCase().contains(query)) {
          records.add(record);
        }
      }
    }
    records.sort((a, b) => b.performedAt.compareTo(a.performedAt));
    return records;
  }

  int totalSpending({required List<MaintenanceRecord> records}) {
    int total = 0;
    for (final record in records) {
      total += record.cost;
    }
    return total;
  }

  Map<int, int> spendingByVehicle({required List<MaintenanceRecord> records}) {
    final totals = <int, int>{};
    for (final record in records) {
      totals[record.vehicleId] = (totals[record.vehicleId] ?? 0) + record.cost;
    }
    return totals;
  }
}
