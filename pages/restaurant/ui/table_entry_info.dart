// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';

import '../../../constants.dart';
import '../../../services/api_services.dart';

/// Key under which a busy table's last open order is stashed on the position
/// map (next to `positionEntry`), so the detailed "Tables Info" card can show
/// the customer / waiter of the running session without fetching per card.
const String kTableLastOrderKey = 'lastOrder';

/// Entry id the stashed order belongs to; a new table session (new entry id)
/// invalidates the stash and triggers a refetch.
const String _lastOrderEntryIdKey = 'lastOrderEntryId';

/// Fetches the last order of every busy table in [positions] and attaches it
/// to the position map under [kTableLastOrderKey]. Batched so a full floor
/// doesn't fire all requests at once. Positions whose current entry already
/// has its order attached are skipped. Returns true when anything changed.
Future<bool> attachLastOrdersToBusyTables(
    List positions, BuildContext context) async {
  final pending = positions.where((p) {
    if (p is! Map) return false;
    final entry = p['positionEntry'];
    if (entry is! Map) return false;
    final id = entry['position_entry_id']?.toString();
    if (id == null || id.isEmpty || id == nullId) return false;
    return p[_lastOrderEntryIdKey]?.toString() != id;
  }).toList();
  if (pending.isEmpty) return false;

  const batchSize = 6;
  var changed = false;
  for (var i = 0; i < pending.length; i += batchSize) {
    final batch = pending.skip(i).take(batchSize);
    await Future.wait(batch.map((p) async {
      final position = p as Map;
      final entryId =
          (position['positionEntry'] as Map)['position_entry_id'].toString();
      try {
        final order = await getLastOrderOfPosition(
          entryId,
          0,
          context,
          showPaymentOrder: true,
        );
        position[kTableLastOrderKey] =
            order == null ? null : Map<String, dynamic>.from(order);
        position[_lastOrderEntryIdKey] = entryId;
        changed = true;
      } catch (_) {
        // Left unmarked so the next toggle/refresh retries this table.
      }
    }));
  }
  return changed;
}
