/// Fleet / vehicle (API: `/fleet/*`).
class Fleet {
  String? fleetId;
  String? defaultDriverId;
  String? name;
  String? defaultDriverName;
  String? type;
  String? registrationPlate;
  num? height;
  num? length;
  num? width;
  num? weight;
  num? capacity;
  String? color;
  int? fabricationYear;
  String? remark;
  String? photo;
  bool? isActive;
  bool? isGps;
  String? make;
  String? model;
  String? vin;
  bool? isInternalTruck;
  String? transactionEmployeeId;
  String? branchId;
  String? companyId;

  Fleet({
    this.fleetId,
    this.defaultDriverId,
    this.name,
    this.defaultDriverName,
    this.type,
    this.registrationPlate,
    this.height,
    this.length,
    this.width,
    this.weight,
    this.capacity,
    this.color,
    this.fabricationYear,
    this.remark,
    this.photo,
    this.isActive,
    this.isGps,
    this.make,
    this.model,
    this.vin,
    this.isInternalTruck,
    this.transactionEmployeeId,
    this.branchId,
    this.companyId,
  });

  Fleet.fromMap(Map<String, dynamic> map) {
    fleetId = _s(map, const ['fleetId', 'fleet_id', 'FleetId', 'id']);
    defaultDriverId =
        _s(map, const ['defaultDriverId', 'default_driver_id', 'driverId']);
    name = _s(map, const ['name', 'fleetName', 'fleet_name']);
    defaultDriverName =
        _s(map, const ['defaultDriverName', 'default_driver_name']);
    type = _s(map, const ['type']);
    registrationPlate =
        _s(map, const ['registrationPlate', 'registration_plate', 'plate']);
    height = _n(map['height'] ?? map['Height']);
    length = _n(map['length'] ?? map['Length']);
    width = _n(map['width'] ?? map['Width']);
    weight = _n(map['weight'] ?? map['Weight']);
    capacity = _n(map['capacity'] ?? map['Capacity']);
    color = _s(map, const ['color']);
    fabricationYear = _i(map['fabricationYear'] ?? map['fabrication_year']);
    remark = _s(map, const ['remark', 'remarks']);
    photo = _s(map, const ['photo', 'image', 'imageData']);
    isActive = _b(map['isActive'] ?? map['is_active']);
    isGps = _b(map['isGps'] ?? map['is_gps']);
    make = _s(map, const ['make']);
    model = _s(map, const ['model']);
    vin = _s(map, const ['vin']);
    isInternalTruck = _b(map['isInternalTruck'] ?? map['is_internal_truck']);
    transactionEmployeeId = _s(map, const [
      'transactionEmployeeId',
      'transaction_employee_id',
      'employeeId',
    ]);
    branchId = _s(map, const ['branchId', 'branch_id']);
    companyId = _s(map, const ['companyId', 'company_id']);
  }

  static String? _s(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return null;
  }

  static bool? _b(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    return v == 1 || v == '1' || v.toString().trim().toLowerCase() == 'true';
  }

  static int? _i(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static num? _n(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    return num.tryParse(v.toString());
  }

  /// Payload for `POST /fleet/Create` and `POST /fleet/Update` (Swagger camelCase).
  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      if (fleetId != null && fleetId!.isNotEmpty) 'fleetId': fleetId,
      'defaultDriverId': defaultDriverId,
      'name': name,
      'defaultDriverName': defaultDriverName,
      'type': type,
      'registrationPlate': registrationPlate,
      'height': height ?? 0,
      'length': length ?? 0,
      'width': width ?? 0,
      'weight': weight ?? 0,
      'capacity': capacity ?? 0,
      'color': color,
      'fabricationYear': fabricationYear ?? 0,
      'remark': remark,
      'photo': photo,
      'isActive': isActive ?? true,
      'isGps': isGps ?? false,
      'make': make,
      'model': model,
      'vin': vin,
      'isInternalTruck': isInternalTruck ?? false,
      'transactionEmployeeId': transactionEmployeeId,
      'branchId': branchId,
      'companyId': companyId,
    };
  }

  Map<String, dynamic> toMap() => toApiMap();
}

