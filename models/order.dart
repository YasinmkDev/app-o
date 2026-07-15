import 'package:hive/hive.dart';
part 'order.g.dart';
@HiveType(typeId: 0)
class Order {
  @HiveField(0)
  final String createdBy;
  @HiveField(1)
  final String orderId;
  @HiveField(2)
  final int orderStatusId;
  @HiveField(3)
  final int orderNo;
  @HiveField(4)
  final int isOpen;
  @HiveField(5)
  final int isPayed;
  @HiveField(6)
  final int orderTypeId;
  @HiveField(7)
  final String branchId;
  @HiveField(8)
  final double totalOrder;
  @HiveField(9)
  final double totalWithDiscount;
  @HiveField(10)
  final double discount;
  @HiveField(11)
  final String customerId;
  @HiveField(12)
  final double tax;
  @HiveField(13)
  final String orderDate;
  @HiveField(14)
  final String saleEmployeeId;
  @HiveField(15)
  final String positionEntryId;
  @HiveField(16)
  final String taxId;
  @HiveField(17)
  final String measureId;
  @HiveField(18)
  final String moneyTypeId;
  @HiveField(19)
  final bool isPrint;
  @HiveField(20)
  final String dueDate;
  @HiveField(21)
  final int guestNo;
  @HiveField(22)
  final String categoryName;


  Order(
       {
    required this.createdBy,
    required this.orderId,
    required this.orderStatusId,
    required this.orderNo,
    required this.isOpen,
    required this.isPayed,
    required this.orderTypeId,
    required this.branchId,
    required this.totalOrder,
    required this.totalWithDiscount,
    required this.discount,
    required this.customerId,
    required this.tax,
    required this.taxId,
    required this.orderDate,
    required this.saleEmployeeId,
    required this.positionEntryId,
         required this.measureId,
         required this.moneyTypeId,
         required this.isPrint,
      required this.dueDate,
         required this.guestNo,
         required this.categoryName,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    createdBy: json['created_by'],
    orderId: json['order_id'],
    orderStatusId: json['order_status_id'],
    orderNo: json['order_no'],
    isOpen: json['is_open'],
    isPayed: json['is_payed'],
    orderTypeId: json['order_type_id'],
    branchId: json['branch_id'],
    totalOrder: json['total_order'],
    totalWithDiscount: json['totalwithDisocunt'],
    discount: json['discount'],
    customerId: json['customer_id'],
    tax: json['tax'],
    orderDate: json['order_date'],
    saleEmployeeId: json['sale_employee_id'],
    positionEntryId: json['position_entry_id'],
    taxId: json["tax_id"],
    measureId: json['measure_id'], moneyTypeId: json["money_type_id"],
    isPrint: json['is_printed'],
    dueDate: json['due_date'],
    guestNo: json['guest_no'],
    categoryName: json["categoryName"],
  );

  Map<String, dynamic> toJson() => {
    'created_by': createdBy,
    // 'order_id': orderId,
    'order_status_id': orderStatusId,
    'order_no': orderNo,
    'is_open': isOpen,
    'is_payed': isPayed,
    'order_type_id': orderTypeId,
    'branch_id': branchId,
    'total_order': totalOrder,
    'totalwithDisocunt': totalWithDiscount,
    'discount': discount,
    'customer_id': customerId,
    'tax': tax,
    'order_date': orderDate,
    'sale_employee_id': saleEmployeeId,
    'position_entry_id': positionEntryId,
    'tax_id': taxId,
    'measure_id': measureId,
    'money_type_id': moneyTypeId,
    'is_printed': isPrint,
    'due_date ': dueDate,
    'guest_no ': guestNo,
    'category ': guestNo,
  };
  Map<String, dynamic> toUpdateJson() => {
    'created_by': createdBy,
    'order_id': orderId,
    'order_status_id': orderStatusId,
    'order_no': orderNo,
    'is_open': isOpen,
    'is_payed': isPayed,
    'order_type_id': orderTypeId,
    'branch_id': branchId,
    'total_order': totalOrder,
    'totalwithDisocunt': totalWithDiscount,
    'discount': discount,
    'customer_id': customerId,
    'tax': tax,
    'order_date': orderDate,
    'sale_employee_id': saleEmployeeId,
    'position_entry_id': positionEntryId,
    'tax_id': taxId,
    'measure_id': measureId,
    'money_type_id': moneyTypeId,
    'is_printed': isPrint,
    'due_date ': dueDate,
    'guest_no ': guestNo,
    'category ': guestNo,
  };
}
