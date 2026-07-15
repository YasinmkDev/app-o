import 'package:isar/isar.dart';

part 'administration_entity.g.dart';

@collection
class AdministrationEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String administrationId;

  @Index(caseSensitive: false)
  late String name;

  String? value;

  @Index()
  String? roleId;

  /// Optional: your API route is "GetAllByBranch/$branchId",
  /// if the payload doesn't include branchId we’ll set it from the call.
  @Index()
  String? branchId;

  /// Optional, in case your delta endpoint provides a timestamp
  @Index()
  DateTime? updatedOn;

  /// Optional soft-delete flag if your API provides it
  bool? isActive;
}
