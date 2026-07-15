/// Inventory movement `orderStatusId` values (branch transfer / warehouse flow).
abstract final class InventoryMovementStatus {
  static const int opened = 0;
  static const int requested = 1;
  static const int moveOut = 2;
  static const int inWarehouse = 3;
  static const int increaseInWarehouse = 4;
  static const int decreaseInWarehouse = 5;
  static const int requestAccepted = 6;

  static int parse(dynamic v) {
    if (v is int) return v;
    return int.tryParse(v?.toString() ?? '') ?? opened;
  }

  static String labelKey(int status) {
    switch (status) {
      case opened:
        return 'inv_movement_status_opened';
      case requested:
        return 'inv_movement_status_requested';
      case moveOut:
        return 'inv_movement_status_move_out';
      case inWarehouse:
        return 'inv_movement_status_in_warehouse';
      case increaseInWarehouse:
        return 'inv_movement_status_increase_wh';
      case decreaseInWarehouse:
        return 'inv_movement_status_decrease_wh';
      case requestAccepted:
        return 'inv_movement_status_request_accepted';
      default:
        return 'inv_movement_status_unknown';
    }
  }
}
