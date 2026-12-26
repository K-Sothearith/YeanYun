import 'maintenance_plan.dart';
import 'maintenance_record.dart';
import 'odometer_reading.dart';
import 'vehicle.dart';

final class VehicleAggregate {
  final Vehicle vehicle;
  final List<OdometerReading> odometerReadings;
  final List<MaintenancePlan> maintenancePlans;
  final List<MaintenanceRecord> maintenanceRecords;

  VehicleAggregate({
    required this.vehicle,
    required List<OdometerReading> odometerReadings,
    required List<MaintenancePlan> maintenancePlans,
    required List<MaintenanceRecord> maintenanceRecords,
  }) : odometerReadings = List.unmodifiable(odometerReadings),
       maintenancePlans = List.unmodifiable(maintenancePlans),
       maintenanceRecords = List.unmodifiable(maintenanceRecords);
}
