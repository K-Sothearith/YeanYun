enum VehicleType { motorcycle, conventionalCar, electricCar, truck }

enum ElectricVehicleSubtype { bev, erev, phev }

class Vehicle {
  final String _id;
  final String _name;
  final VehicleType _type;
  final DateTime _addedAt;
  final bool _isArchived;
  final ElectricVehicleSubtype? _subtype;
  final String? _model;
  final String? _notes;

  Vehicle({
    required this._id,
    required this._name,
    required this._type,
    required DateTime addedAt,
    this._isArchived = false,
    this._subtype,
    this._model,
    this._notes,
  }) : _addedAt = addedAt.toUtc();

  String get id => _id;
  String get name => _name;
  VehicleType get type => _type;
  DateTime get addedAt => _addedAt;
  bool get isArchived => _isArchived;
  ElectricVehicleSubtype? get subtype => _subtype;
  String? get model => _model;
  String? get notes => _notes;
}
