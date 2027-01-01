import '../models/odometer_reading.dart';
import '../models/vehicle.dart';
import '../models/vehicle_aggregate.dart';
import 'garage_service.dart';

class VehicleService {
  final GarageService _garage;

  VehicleService({required this._garage});

  List<VehicleAggregate> getVehicles({VehicleType? type}) {
    final List<VehicleAggregate> vehicles = [];
    for (final data in _garage.vehicles.values) {
      if (type == null || data.vehicle.vehicleType == type) {
        vehicles.add(getVehicle(vehicleId: data.vehicle.vehicleId));
      }
    }
    return vehicles;
  }

  VehicleAggregate getVehicle({required int vehicleId}) {
    final data = _garage.getVehicle(vehicleId: vehicleId);
    return VehicleAggregate(
      vehicle: data.vehicle,
      odometerReadings: data.readings,
      maintenancePlans: data.plans,
      maintenanceRecords: data.records,
    );
  }

  int addVehicle({
    required String model,
    required VehicleType vehicleType,
    required int initialKm,
    int? manufacturedYear,
    String? note,
  }) {
    if (model.trim().isEmpty || initialKm < 0) {
      throw ArgumentError('Enter a model and non-negative mileage.');
    }
    final id = _garage.nextId();
    final vehicle = Vehicle(
      vehicleId: id,
      model: model.trim(),
      vehicleType: vehicleType,
      manufacturedYear: manufacturedYear,
      note: note,
    );
    final reading = OdometerReading(
      id: _garage.nextId(),
      vehicleId: id,
      odometerKm: initialKm,
      recordedAt: DateTime.now(),
    );
    _garage.vehicles[id] = VehicleData(
      vehicle: vehicle,
      initialReading: reading,
    );
    return id;
  }

  void updateVehicle({required Vehicle vehicle}) {
    final trimmedModel = vehicle.model.trim();
    if (trimmedModel.isEmpty) throw ArgumentError('Enter a model');
    final data = _garage.getVehicle(vehicleId: vehicle.vehicleId);
    data.vehicle = Vehicle(
      vehicleId: vehicle.vehicleId,
      model: trimmedModel,
      vehicleType: vehicle.vehicleType,
      manufacturedYear: vehicle.manufacturedYear,
      note: vehicle.note,
    );
  }
}