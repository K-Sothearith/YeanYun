import 'garage_service.dart';
import 'maintenance_plan_service.dart';
import 'maintenance_record_service.dart';
import 'odometer_reading_service.dart';
import 'vehicle_service.dart';

class YeanYeanService {
  final GarageService garage = GarageService();
  late final VehicleService vehicles = VehicleService(garage: garage);
  late final MaintenancePlanService plans = MaintenancePlanService(
    garage: garage,
  );
  late final MaintenanceRecordService records = MaintenanceRecordService(
    garage: garage,
  );
  late final OdometerReadingService odometer = OdometerReadingService(
    garage: garage,
  );
}
