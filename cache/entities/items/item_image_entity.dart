import 'package:isar/isar.dart';

part 'item_image_entity.g.dart';

@collection
class ItemImageEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String itemId;

  // store raw bytes (decoded from base64)
  late List<int> bytes;

  String? mime;           // e.g., "image/png" if you know it
  DateTime? updatedOn;    // for cache invalidation if image changes
}
