import 'package:isar/isar.dart';

part 'category_image_entity.g.dart';

@collection
class CategoryImageEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String categoryId;

  late List<int> bytes;
  String? mime;
  DateTime? updatedOn;
}
