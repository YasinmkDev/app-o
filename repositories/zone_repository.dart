import 'package:flutter/material.dart';
import 'package:resturantpos/services/api_services.dart' as api;

/// Repository for zone-related API calls (positions/zones).
/// Use this instead of calling api_services zone methods directly.
class ZoneRepository {
  /// Fetch zones for a branch. Returns raw API response (List or Map with 'data').
  Future<dynamic> getZonesByBranchId(String branchId) async {
    return api.getZones(branchId);
  }

  /// Create or update a zone. Uses Add for new zones, Update for existing.
  /// Payload: positionZoneId, positionZoneName, positionZoneNumber,
  /// numberPositionsOnZone, description, branchId, isActive, backgroundColor,
  /// imageData, employeeId, companyId.
  /// Returns service result { isSuccessful, data, ... }.
  Future<dynamic> saveZone(Map<String, dynamic> zone,
      {bool isUpdate = false}) async {
    if (isUpdate) {
      return api.updateZone(zone);
    }
    return api.addZone(zone);
  }

  /// Fetch a single zone by id.
  Future<Map?> getZoneById(String zoneId, BuildContext context) async {
    return api.getZoneById(zoneId, context);
  }

  /// Soft delete a zone. Requires zoneId, employeeId, branchId.
  Future<dynamic> deleteZone(String zoneId, String employeeId, String branchId) async {
    return api.deleteZone(zoneId, employeeId, branchId);
  }
}
