enum VehicleType { motorCycle, conventionalCar, evCar, phevCar, truck }

class Vehicle {
  final int _vehicleId;
  String model;
  VehicleType vehicleType;
  int? manufacturedYear;
  String? note;

  Vehicle({
    required this._vehicleId, 
    required this.model, 
    required this.vehicleType,
    this.manufacturedYear,
    this.note
  });

  int get vehicleId => _vehicleId;
}
