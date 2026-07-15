import 'package:isar/isar.dart';

part 'category_entity.g.dart';

@collection
class CategoryEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String categoryId;

  @Index(caseSensitive: false)
  String? categoryName;

  @Index()
  String? parentCategoryId;

  int? color;

  // Flags
  bool? isActive;
  bool? isMenu;

  // Scope
  @Index()
  String? branchId;
  @Index()
  String? companyId;
  @Index()
  String? employeeId;

  // JSON fields
  String? customFields;

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
