import '../models/maintenance_plan.dart';
import '../models/maintenance_record.dart';
import '../models/odometer_reading.dart';
import '../models/vehicle.dart';

class GarageService {
  final Map<int, VehicleData> vehicles = {};
  int _nextId = 1;

  int nextId() => _nextId++;

  VehicleData getVehicle({required int vehicleId}) {
    final data = vehicles[vehicleId];
    if (data == null) throw ArgumentError('Unknown vehicle $vehicleId');
    return data;
  }
}

class VehicleData {
  Vehicle vehicle;
  final List<OdometerReading> readings;
  final List<MaintenancePlan> plans = [];
  final List<MaintenanceRecord> records = [];

  VehicleData({required this.vehicle, required OdometerReading initialReading})
    : readings = [initialReading];
}
