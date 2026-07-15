import 'package:flutter/foundation.dart';
import 'package:resturantpos/services/hive_services.dart';

class SyncManager {
  /// Checks if the server has a newer modification date for the given entity.
  /// If it does, updates the local Hive timestamp and returns true (indicating
  /// that a fresh fetch is required).
  static Future<bool> hasUpdates(
      String entityName, Future<DateTime?> Function() fetchRemoteDate) async {
    try {
      final hiveService = HiveService();
      final localDate = await hiveService.getLastSyncDate(entityName);
      final remoteDate = await fetchRemoteDate();

      if (remoteDate == null) {
        // If we failed to get a remote date, assume no updates to prevent
        // unnecessary full fetches (or assume updates if local is missing).
        return localDate == null;
      }

      if (localDate == null || remoteDate.isAfter(localDate)) {
        debugPrint('SyncManager: Updates found for $entityName (Local: $localDate, Remote: $remoteDate)');
        // We eagerly update the sync date so the next launch won't refetch
        // even if this fetch fails (to prevent infinite crash loops), though
        // updating it AFTER a successful fetch is technically safer.
        await hiveService.setLastSyncDate(entityName, remoteDate);
        return true;
      }

      debugPrint('SyncManager: No updates for $entityName. Using local cache.');
      return false;
    } catch (e) {
      debugPrint('SyncManager Error checking updates for $entityName: $e');
      // On error, fallback to false (use cache) unless we have no cache
      return false;
    }
  }
}
