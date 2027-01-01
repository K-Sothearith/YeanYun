import 'package:flutter_test/flutter_test.dart';
import '../lib/models/maintenance_plan.dart';
import '../lib/models/vehicle.dart';
import '../lib/services/yeanyean_service.dart';

void main() {
  late YeanYeanService service;

  setUp(() {
    service = YeanYeanService();
  });

  test('Add, update, and filter vehicles', () {
    final carId = service.vehicles.addVehicle(
      model: '  Camry  ',
      vehicleType: VehicleType.conventionalCar,
      initialKm: 10000,
    );
    service.vehicles.addVehicle(
      model: 'Click',
      vehicleType: VehicleType.motorCycle,
      initialKm: 2000,
    );

    final all = service.vehicles.getVehicles();
    expect(all.length, 2);

    final cars = service.vehicles.getVehicles(type: VehicleType.conventionalCar);
    expect(cars.length, 1);
    expect(cars.first.vehicle.model, 'Camry');

    service.vehicles.updateVehicle(
      vehicle: Vehicle(
        vehicleId: carId,
        model: '  Camry Hybrid  ',
        vehicleType: VehicleType.conventionalCar,
        manufacturedYear: 2022,
      ),
    );
    final updated = service.vehicles.getVehicle(vehicleId: carId);
    expect(updated.vehicle.model, 'Camry Hybrid');
    expect(updated.vehicle.manufacturedYear, 2022);
  });

  test('Odometer check-in rejects decreasing mileage', () {
    final id = service.vehicles.addVehicle(
      model: 'Q07',
      vehicleType: VehicleType.phevCar,
      initialKm: 5000,
    );

    service.odometer.checkIn(vehicleId: id, km: 5500);
    expect(
      service.vehicles.getVehicle(vehicleId: id).odometerReadings.last.odometerKm,
      5500,
    );

    expect(
      () => service.odometer.checkIn(vehicleId: id, km: 5400),
      throwsArgumentError,
    );
  });

  test('Plan status and garageCounts calculate correctly', () {
    final id = service.vehicles.addVehicle(
      model: 'GX 470',
      vehicleType: VehicleType.conventionalCar,
      initialKm: 10000,
    );
    final today = DateTime(2027, 1, 1);

    final planId = service.plans.addPlan(
      vehicleId: id,
      title: 'Oil change',
      dueKm: 10000,
      dueAt: today,
    );

    final vehicle = service.vehicles.getVehicle(vehicleId: id);
    final plan = vehicle.maintenancePlans.firstWhere(
      (p) => p.maintenancePlanId == planId,
    );

    expect(
      service.plans.status(plan: plan, currentKm: 9500, today: DateTime(2026, 12, 20)),
      PlanStatus.upcoming,
    );
    expect(
      service.plans.status(plan: plan, currentKm: 10000, today: today),
      PlanStatus.due,
    );
    expect(
      service.plans.status(plan: plan, currentKm: 10001, today: today),
      PlanStatus.overdue,
    );

    final counts = service.plans.garageCounts(
      vehicles: service.vehicles.getVehicles(),
      today: today,
    );
    expect(counts['total'], 1);
    expect(counts['due'], 1);
  });

  test('Logging maintenance records history and spending totals', () {
    final v1 = service.vehicles.addVehicle(
      model: 'Camry',
      vehicleType: VehicleType.conventionalCar,
      initialKm: 10000,
    );
    final v2 = service.vehicles.addVehicle(
      model: 'Click',
      vehicleType: VehicleType.motorCycle,
      initialKm: 1000,
    );

    final p1 = service.plans.addPlan(
      vehicleId: v1,
      title: 'Oil change',
      intervalKm: 5000,
    );
    final p2 = service.plans.addPlan(
      vehicleId: v2,
      title: 'Brake pad',
      dueKm: 1000,
    );

    service.records.logMaintenance(vehicleId: v1, planId: p1, cost: 50);
    service.records.logMaintenance(vehicleId: v2, planId: p2, cost: 20);

    expect(service.vehicles.getVehicle(vehicleId: v2).maintenancePlans, isEmpty);

    final remainingPlan =
        service.vehicles.getVehicle(vehicleId: v1).maintenancePlans.single;
    expect(remainingPlan.dueKm, 15000);

    final history = service.records.history(
      vehicles: service.vehicles.getVehicles(),
    );
    expect(history.length, 2);
    expect(service.records.totalSpending(records: history), 70);

    final byVehicle = service.records.spendingByVehicle(records: history);
    expect(byVehicle[v1], 50);
    expect(byVehicle[v2], 20);
  });
}