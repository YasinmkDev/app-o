// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_line.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderLineAdapter extends TypeAdapter<OrderLine> {
  @override
  final int typeId = 1;

  @override
  OrderLine read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderLine(
      orderLineId: fields[0] as String?,
      note: fields[9] as String,
      orderId: fields[1] as String?,
      itemId: fields[2] as String?,
      parentOrderLineId: fields[12] as String?,
      tax: fields[13] as String?,
      quantity: fields[3] as double?,
      price: fields[5] as double?,
      name: fields[8] as String?,
      matrix: (fields[7] as Map?)?.cast<dynamic, dynamic>(),
      barcode: fields[10] as String?,
      sku: fields[11] as String?,
      total: fields[4] as double?,
      modifiers: (fields[6] as List).cast<dynamic>(),
      customerSplit: fields[14] as String?,
      printTime: fields[15] as String?,
      isPrintToKitchen: fields[16] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, OrderLine obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.orderLineId)
      ..writeByte(1)
      ..write(obj.orderId)
      ..writeByte(2)
      ..write(obj.itemId)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.total)
      ..writeByte(5)
      ..write(obj.price)
      ..writeByte(6)
      ..write(obj.modifiers)
      ..writeByte(7)
      ..write(obj.matrix)
      ..writeByte(8)
      ..write(obj.name)
      ..writeByte(9)
      ..write(obj.note)
      ..writeByte(10)
      ..write(obj.barcode)
      ..writeByte(11)
      ..write(obj.sku)
      ..writeByte(12)
      ..write(obj.parentOrderLineId)
      ..writeByte(13)
      ..write(obj.tax)
      ..writeByte(14)
      ..write(obj.customerSplit)
      ..writeByte(15)
      ..write(obj.printTime)
      ..writeByte(16)
      ..write(obj.isPrintToKitchen);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderLineAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
