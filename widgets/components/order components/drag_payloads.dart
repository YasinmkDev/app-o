import '../../../models/order_line.dart';

sealed class DragPayload {
  const DragPayload();
}

class DragPayloadProduct extends DragPayload {
  const DragPayloadProduct({
    required this.productId,
    required this.product,
  });

  final String productId;
  final Map<String, dynamic> product;
}

class DragPayloadOrderLine extends DragPayload {
  const DragPayloadOrderLine({
    required this.fromGuestId,
    required this.lineId,
    required this.orderLine,
  });

  final String fromGuestId;
  final String lineId;
  final OrderLine orderLine;
}

class DragPayloadModifier extends DragPayload {
  const DragPayloadModifier({
    required this.modifierId,
    required this.modifier,
    required this.itemId,
  });

  final String modifierId;
  final Map<String, dynamic> modifier;
  final String itemId;
}

String extractProductId(Map<String, dynamic> product) {
  final raw = product["item_id"] ??
      product["id"] ??
      product["itemId"] ??
      product["product_id"] ??
      product["productId"];
  return raw?.toString() ?? "";
}
