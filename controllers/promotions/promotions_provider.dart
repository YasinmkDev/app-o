// promotions_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../global/global_vars.dart';

// These three should point to YOUR already-loaded lists.
// Replace the bodies to return your in-memory lists (no network here).
final allPromotionsProvider = Provider<List>((ref) {
  // TODO: replace with your real list source kept in memory
  return promotions; // e.g., a global or a repository cache
});

final allPromotionLinesProvider = Provider<List>((ref) {
  return promotionLines;
});

final allItemsProvider = Provider<List>((ref) {
  return items;
});

// Fast lookup map: itemId -> item
final itemsIndexByIdProvider =
Provider<Map<String, Map<String, dynamic>>>((ref) {
  final items = ref.watch(allItemsProvider);
  final map = <String, Map<String, dynamic>>{};
  for (final it in items) {
    final id = (it['item_id'] ?? it['itemId'])?.toString();
    if (id != null) map[id] = Map<String, dynamic>.from(it);
  }
  return map;
});

// Active promotions now (date-window + isActive)
final activePromotionsProvider = Provider<List>((ref) {
  final promos = ref.watch(allPromotionsProvider);
  final now = DateTime.now();
  return promos.where((p) => _isPromotionActive(p, now)).toList();
});

// Lines for a promotionId
final promotionLinesForProvider = Provider.family<List<Map<String, dynamic>>, String>((ref, promotionId) {
  final lines = ref.watch(allPromotionLinesProvider);
  return lines
      .where((l) => (l['promotionId'] ?? '').toString() == promotionId)
      .map((l) => Map<String, dynamic>.from(l))
      .toList();
});

// Lines -> Items
final promotionLineItemsProvider = Provider.family<List<Map<String, dynamic>>, String>((ref, promotionId) {
  final lines = ref.watch(promotionLinesForProvider(promotionId));
  final itemsById = ref.watch(itemsIndexByIdProvider);
  final result = <Map<String, dynamic>>[];
  for (final line in lines) {
    final itemId = (line['itemId'] ?? '').toString();
    final item = itemsById[itemId];
    if (item != null) {
      result.add(item);
    }
  }
  return result;
});

// ---------------- Utils ----------------

DateTime? _parseIsoOrNull(dynamic dateValue) {
  if (dateValue == null) return null;
  final s = dateValue.toString();
  if (s.isEmpty) return null;
  try {
    return DateTime.parse(s).toLocal();
  } catch (_) {
    return null;
  }
}

/// A promo is active when:
/// - isActive == true (if present),
/// - now >= from (or from is null/0001-01-01) and now <= to (or to is null)
bool _isPromotionActive(Map<String, dynamic> p, DateTime now) {
  final isActive = p['isActive'] is bool ? p['isActive'] as bool : true;

  final fromRaw = p['fromDateTime'];
  final toRaw   = p['toDate'] ?? p['toDateTime'];

  final from = _parseIsoOrNull(fromRaw);
  final to   = _parseIsoOrNull(toRaw);

  // Treat "0001-01-01T00:00:00" as open (null)
  bool isOpenStart = false;
  if (from != null && from.year == 1) isOpenStart = true;

  final startsOk = isOpenStart || from == null || !now.isBefore(from);
  final endsOk   = to == null || !now.isAfter(to);

  return isActive && startsOk && endsOk;
}

/// Promotion lines that reference [itemId].
List<Map<String, dynamic>> promotionLinesForItemId(String itemId) {
  final id = itemId.toString();
  return promotionLines
      .where((line) {
        if (line is! Map) return false;
        final lineItemId =
            (line['itemId'] ?? line['item_id'])?.toString();
        return lineItemId == id;
      })
      .map((line) => Map<String, dynamic>.from(line as Map))
      .toList();
}

/// Active promotions that include [itemId] via promotion lines.
List<Map<String, dynamic>> activePromotionsForItemId(String itemId) {
  final lines = promotionLinesForItemId(itemId);
  final promoIds = lines
      .map((l) => (l['promotionId'] ?? '').toString())
      .where((id) => id.isNotEmpty)
      .toSet();
  if (promoIds.isEmpty) return const [];

  final now = DateTime.now();
  return promotions
      .where((p) {
        if (p is! Map) return false;
        final pid = (p['promotionId'] ?? '').toString();
        return promoIds.contains(pid);
      })
      .map((p) => Map<String, dynamic>.from(p as Map))
      .where((p) => _isPromotionActive(p, now))
      .toList();
}
