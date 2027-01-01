import '../models/odometer_reading.dart';
import 'garage_service.dart';

class OdometerReadingService {
  final GarageService _garage;

  OdometerReadingService({required this._garage});

  int checkIn({required int vehicleId, required int km, String? notes}) {
    final readings = _garage.getVehicle(vehicleId: vehicleId).readings;
    if (km < readings.last.odometerKm) {
      throw ArgumentError('Mileage cannot decrease.');
    }
    final id = _garage.nextId();
    readings.add(
      OdometerReading(
        id: id,
        vehicleId: vehicleId,
        odometerKm: km,
        recordedAt: DateTime.now(),
        notes: notes,
      ),
    );
    return id;
  }
}
