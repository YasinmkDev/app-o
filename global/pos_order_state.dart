import 'package:flutter/cupertino.dart';
import 'package:resturantpos/services/api_services.dart';
import '../models/order_line.dart';

class PosOrderState extends ChangeNotifier {
  Map<String, List<OrderLine>> splitLists = {};
  List<OrderLine> posOrderLines = [];
  List selPaymentTypes = [];
  int numGuests = 0;
  bool isLoadingUpdateOrderLine = false;

  void addSplit() {
    numGuests += 1;
    splitLists["Guest $numGuests"] = [];
    notifyListeners();
  }

  void resetSplit() {
    numGuests = 0;
    splitLists.clear();
    notifyListeners();
  }

  void addSplitOrderLines(OrderLine line, String guest) {
    if (splitLists[guest] != null) {
      this.splitLists[guest]!.add(line);
    } else {
      numGuests += 1;
      splitLists = {...splitLists, guest: []};
      this.splitLists[guest]!.add(line);
    }
    notifyListeners();
  }

  void addSplitOrderLineModifier(OrderLine line, String guestName, modifier) {
    int index = this.splitLists[guestName]!.indexOf(line);
    this.splitLists[guestName]!.elementAt(index).modifiers.add(modifier);
    notifyListeners();
  }

  void addSplitOrderLineMatrix(OrderLine line, String guestName, matrix) {
    int index = this.splitLists[guestName]!.indexOf(line);
    this.splitLists[guestName]!.elementAt(index).matrix = matrix;
    notifyListeners();
  }

  void addPosOrderLine(OrderLine line) {
    this.posOrderLines.add(line);
    notifyListeners();
  }

  void addSelPaymentType(selPaymentTypes) {
    this.selPaymentTypes.add(selPaymentTypes);
    notifyListeners();
  }

  void removeSelPaymentType(selPaymentTypes) {
    this.selPaymentTypes.remove(selPaymentTypes);
    notifyListeners();
  }

  void editSelPaymentType(selPaymentTypes) {
    this.selPaymentTypes.remove(selPaymentTypes);
    notifyListeners();
  }

  void clearPosOrderLines() {
    this.posOrderLines.clear;
    notifyListeners();
  }

  void clearSelPaymentTypes() {
    this.selPaymentTypes.clear();
    notifyListeners();
  }

  void clearSplitOrderLines() {
    splitLists = {};
    numGuests = 1;
    notifyListeners();
  }

  // move multiple order line to another guest
  void moveSelectedOrdersToGuest(
      String targetGuestKey, Set selectedOrderLines) {
    if (selectedOrderLines.isEmpty) return;
    // Remove each selected order from its current list
    for (var order in selectedOrderLines) {
      // Find the guest where this order currently exists
      final guestEntry = splitLists.entries.firstWhere(
        (entry) => entry.value.contains(order),
        orElse: () => MapEntry('', []),
      );

      if (guestEntry.key.isNotEmpty) {
        splitLists[guestEntry.key]!.remove(order);
      }

      // Add to target guest
      splitLists[targetGuestKey]!.add(order);
      order.customerSplit = targetGuestKey;
    }

    // Clear selection
    selectedOrderLines.clear();

    notifyListeners(); // if you're using Provider
  }

  // rename guest key
  void renameGuestKey(String oldKey, String newKey) async {
    // Validation checks
    if (newKey.trim().isEmpty ||
        oldKey == newKey ||
        splitLists.containsKey(newKey) ||
        isLoadingUpdateOrderLine) return;
    isLoadingUpdateOrderLine = true;
    // Move list to new key while preserving map insertion order
    final updatedSplitLists = <String, List<OrderLine>>{};
    for (final entry in splitLists.entries) {
      if (entry.key == oldKey) {
        updatedSplitLists[newKey] = entry.value;
      } else {
        updatedSplitLists[entry.key] = entry.value;
      }
    }
    splitLists.clear();
    splitLists.addAll(updatedSplitLists);

    // Update each orderLine's customerSplit
    for (var orderLine in splitLists[newKey]!) {
      orderLine.customerSplit = newKey;
      var status = await updateOrderLine(orderLine).catchError((error) {
        isLoadingUpdateOrderLine = false;
      });
    }
    isLoadingUpdateOrderLine = false;
    notifyListeners(); // Let UI know something changed
  }

  // handle drop single order line to guest
  void handleDrop({
    required OrderLine orderLine,
    required String fromGuestKey,
    required String toGuestKey,
  }) {
    if (splitLists[fromGuestKey] == null || splitLists[toGuestKey] == null)
      return;
    // Remove from old guest
    if (fromGuestKey != toGuestKey) {
      splitLists[fromGuestKey]!.remove(orderLine);
      // Add to new guest
      splitLists[toGuestKey]!.add(orderLine);
      // Update orderLine’s assigned guest
      orderLine.customerSplit = toGuestKey;
      notifyListeners();
    }
  }

  void handleRemove(OrderLine orderLine, String guestName) {
    // Add order to appropriate split list
    splitLists[guestName]!.remove(orderLine);
    splitLists.entries.first.value.add(orderLine); // Remove from main list
    notifyListeners();
  }

  // void handleSwapOrderLine(OrderLine orderLine, String oldGuest, String newGuest) {
  //   // Add order to appropriate split list
  //   print(oldGuest);
  //   print(newGuest);
  //   print("is the guest");
  //   if (newGuest != oldGuest) {
  //     orderLine.customerSplit = newGuest;
  //     splitLists[newGuest]!.add(orderLine);
  //     splitLists[oldGuest]
  //         ?.removeWhere((element) => element.itemId == orderLine.itemId);
  //     notifyListeners();
  //   }
  // }

  void handleRemoveGuest(String guestName) {
    // Add order to appropriate split list
    splitLists.entries.first.value
        .addAll(splitLists[guestName]!); // Remove from main list
    splitLists.remove(guestName);
    numGuests -= 1;
    notifyListeners();
  }

  void handleReorder(int oldIndex, int newIndex, int guestIndex) {
    // Get the actual key from the map by index
    String guestKey = splitLists.keys.elementAt(guestIndex);

    // Adjust index if moving forward
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    // Reorder within the list
    final order = splitLists[guestKey]!.removeAt(oldIndex);
    splitLists[guestKey]!.insert(newIndex, order);

    notifyListeners();
  }
// void handleReorderOrderLines(int oldIndex, int newIndex, int guestIndex) {
//   // Handle reordering within the same split list
//   if (oldIndex < newIndex) {
//     newIndex -= 1; // Adjust for removing element from old position
//   }
//   final order = splitLists[guestIndex].removeAt(oldIndex);
//   splitLists[guestIndex].insert(newIndex, order);
//   notifyListeners();
// }
}
