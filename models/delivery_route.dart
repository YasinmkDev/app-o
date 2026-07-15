/// Delivery / logistics route (API: `/route/*`).
/// Named [DeliveryRoute] to avoid clashing with [Route] from Flutter navigation.
class DeliveryRoute {
  String? routesId;
  String? companyId;
  String? branchId;
  String? employeeId;
  String? routeName;
  String? region;
  String? city;
  String? citySectors;
  /// Driver identifier (recommended for linking to drivers list).
  String? assignedDriverId;
  /// Optional human label (or legacy API field).
  String? assignedDriver;
  String? assignedVehicle;
  bool? isActive;
  String? description;

  DeliveryRoute({
    this.routesId,
    this.companyId,
    this.branchId,
    this.employeeId,
    this.routeName,
    this.region,
    this.city,
    this.citySectors,
    this.assignedDriverId,
    this.assignedDriver,
    this.assignedVehicle,
    this.isActive,
    this.description,
  });

  DeliveryRoute.fromMap(Map<String, dynamic> map) {
    routesId = _s(map, const [
      'routesId',
      'routes_id',
      'RoutesId',
      'routeId',
      'route_id',
    ]);
    companyId = _s(map, const ['companyId', 'company_id']);
    branchId = _s(map, const ['branchId', 'branch_id']);
    employeeId = _s(map, const ['employeeId', 'employee_id']);
    routeName = _s(map, const ['routeName', 'route_name']);
    region = _s(map, const ['region']);
    city = _s(map, const ['city']);
    citySectors = _s(map, const ['citySectors', 'city_sectors']);
    assignedDriverId = _s(map, const [
      'assignedDriverId',
      'assigned_driver_id',
      'driverId',
      'driver_id',
    ]);
    assignedDriver = _s(map, const ['assignedDriver', 'assigned_driver']);
    assignedVehicle = _s(map, const ['assignedVehicle', 'assigned_vehicle']);
    description = _s(map, const ['description']);

    final rawActive = map['isActive'] ?? map['is_active'];
    if (rawActive == null) {
      isActive = null;
    } else if (rawActive is bool) {
      isActive = rawActive;
    } else {
      isActive = rawActive == 1 ||
          rawActive == '1' ||
          rawActive.toString().trim().toLowerCase() == 'true';
    }
  }

  static String? _s(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString();
      }
    }
    return null;
  }

  /// Payload for `POST /route/Add` and `PUT /route/Update` (Swagger camelCase).
  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      if (routesId != null && routesId!.isNotEmpty) 'routesId': routesId,
      if (companyId != null && companyId!.isNotEmpty) 'companyId': companyId,
      if (branchId != null && branchId!.isNotEmpty) 'branchId': branchId,
      if (employeeId != null && employeeId!.isNotEmpty) 'employeeId': employeeId,
      'routeName': routeName,
      'region': region,
      'city': city,
      'citySectors': citySectors,
      if (assignedDriverId != null && assignedDriverId!.isNotEmpty)
        'assignedDriverId': assignedDriverId,
      'assignedDriver': assignedDriver,
      'assignedVehicle': assignedVehicle,
      'isActive': isActive ?? true,
      'description': description,
    };
  }

  Map<String, dynamic> toMap() => toApiMap();

  DeliveryRoute copyWith({
    String? routesId,
    String? companyId,
    String? branchId,
    String? employeeId,
    String? routeName,
    String? region,
    String? city,
    String? citySectors,
    String? assignedDriverId,
    String? assignedDriver,
    String? assignedVehicle,
    bool? isActive,
    String? description,
  }) {
    return DeliveryRoute(
      routesId: routesId ?? this.routesId,
      companyId: companyId ?? this.companyId,
      branchId: branchId ?? this.branchId,
      employeeId: employeeId ?? this.employeeId,
      routeName: routeName ?? this.routeName,
      region: region ?? this.region,
      city: city ?? this.city,
      citySectors: citySectors ?? this.citySectors,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      assignedDriver: assignedDriver ?? this.assignedDriver,
      assignedVehicle: assignedVehicle ?? this.assignedVehicle,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }
}
