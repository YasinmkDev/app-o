import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../cache/entities/administrations/administration_entity.dart';
import '../../cache/entities/items/item_entity.dart';
import '../../cache/entities/items/item_image_entity.dart';
import '../../cache/entities/users/user_entity.dart';
import '../../cache/entities/employees/employee_entity.dart';
import '../../cache/entities/categories/category_entity.dart';
import '../../cache/entities/categories/category_image_entity.dart';
import '../../cache/entities/cash/cash_tray_entity.dart';
import '../../cache/entities/cash/money_count_entity.dart';
import '../../cache/entities/cash/money_count_list_entity.dart';
import '../../cache/entities/production_order/production_order_entity.dart';

late final Isar isar;

class IsarDbService {
  static Future<void> init() async {
    final dir = await getApplicationSupportDirectory();
    isar = await Isar.open(
      [
        ItemEntitySchema,
        ItemImageEntitySchema,
        AdministrationEntitySchema,
        UserEntitySchema,
        EmployeeEntitySchema,
        CategoryEntitySchema,
        CategoryImageEntitySchema,
        CashTrayEntitySchema,
        MoneyCountEntitySchema,
        MoneyCountListEntitySchema,
        ProductionOrderEntitySchema,
      ],
      directory: dir.path,
      inspector: false,
    );
  }

  /// Clear all cached data from Isar database
  static Future<void> clearAllCache() async {
    await isar.writeTxn(() async {
      // Clear all collections
      await isar.itemEntitys.clear();
      await isar.itemImageEntitys.clear();
      await isar.administrationEntitys.clear();
      await isar.userEntitys.clear();
      await isar.employeeEntitys.clear();
      await isar.categoryEntitys.clear();
      await isar.categoryImageEntitys.clear();
      await isar.cashTrayEntitys.clear();
      await isar.moneyCountEntitys.clear();
      await isar.productionOrderEntitys.clear();
      await isar.moneyCountListEntitys.clear();
    });
    print("All cache data cleared successfully");
  }
}
