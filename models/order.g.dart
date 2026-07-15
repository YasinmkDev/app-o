// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 0;

  @override
  Order read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Order(
      createdBy: fields[0] as String,
      orderId: fields[1] as String,
      orderStatusId: fields[2] as int,
      orderNo: fields[3] as int,
      isOpen: fields[4] as int,
      isPayed: fields[5] as int,
      orderTypeId: fields[6] as int,
      branchId: fields[7] as String,
      totalOrder: fields[8] as double,
      totalWithDiscount: fields[9] as double,
      discount: fields[10] as double,
      customerId: fields[11] as String,
      tax: fields[12] as double,
      taxId: fields[16] as String,
      orderDate: fields[13] as String,
      saleEmployeeId: fields[14] as String,
      positionEntryId: fields[15] as String,
      measureId: fields[17] as String,
      moneyTypeId: fields[18] as String,
      isPrint: fields[19] as bool,
      dueDate: fields[20] as String,
      guestNo: fields[21] as int,
      categoryName: fields[22] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer
      ..writeByte(23)
      ..writeByte(0)
      ..write(obj.createdBy)
      ..writeByte(1)
      ..write(obj.orderId)
      ..writeByte(2)
      ..write(obj.orderStatusId)
      ..writeByte(3)
      ..write(obj.orderNo)
      ..writeByte(4)
      ..write(obj.isOpen)
      ..writeByte(5)
      ..write(obj.isPayed)
      ..writeByte(6)
      ..write(obj.orderTypeId)
      ..writeByte(7)
      ..write(obj.branchId)
      ..writeByte(8)
      ..write(obj.totalOrder)
      ..writeByte(9)
      ..write(obj.totalWithDiscount)
      ..writeByte(10)
      ..write(obj.discount)
      ..writeByte(11)
      ..write(obj.customerId)
      ..writeByte(12)
      ..write(obj.tax)
      ..writeByte(13)
      ..write(obj.orderDate)
      ..writeByte(14)
      ..write(obj.saleEmployeeId)
      ..writeByte(15)
      ..write(obj.positionEntryId)
      ..writeByte(16)
      ..write(obj.taxId)
      ..writeByte(17)
      ..write(obj.measureId)
      ..writeByte(18)
      ..write(obj.moneyTypeId)
      ..writeByte(19)
      ..write(obj.isPrint)
      ..writeByte(20)
      ..write(obj.dueDate)
      ..writeByte(21)
      ..write(obj.guestNo)
      ..writeByte(22)
      ..write(obj.categoryName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
