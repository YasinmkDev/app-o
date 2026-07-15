class ComposedItem {
  String? menuProductItemId;
  String? parentItemId;
  String? productId;
  String? matrixCode;
  String? rItemMatrixId;
  String? matrixCodeName;
  String? matrixSku;
  bool? isMust;
  int? quantity;
  int? actualQuantity;
  String? plu;
  String? measureId;
  String? employeeId;
  String? branchId;
  String? companyId;

  ComposedItem({
    this.menuProductItemId,
    this.parentItemId,
    this.productId,
    this.matrixCode,
    this.rItemMatrixId,
    this.matrixCodeName,
    this.matrixSku,
    this.isMust,
    this.quantity,
    this.actualQuantity,
    this.plu,
    this.measureId,
    this.employeeId,
    this.branchId,
    this.companyId,
  });

  ComposedItem.fromMap(Map<String, dynamic> map) {
    menuProductItemId = map['menuProductItemId']?.toString();
    parentItemId = map['parentItemId']?.toString();
    productId = map['productId']?.toString();
    matrixCode = map['matrixCode']?.toString();
    rItemMatrixId = map['rItemMatrixId']?.toString();
    matrixCodeName = map['matrixCodeName']?.toString();
    matrixSku = map['matrixSku']?.toString();
    
    isMust = map['isMust'] is bool
        ? map['isMust']
        : (map['isMust'] == 1 ||
            map['isMust'] == '1' ||
            map['isMust'] == 'true');
    
    quantity = map['quantity'] is int
        ? map['quantity']
        : (map['quantity'] is num
            ? map['quantity'].toInt()
            : int.tryParse(map['quantity']?.toString() ?? ''));
    
    actualQuantity = map['actualQuantity'] is int
        ? map['actualQuantity']
        : (map['actualQuantity'] is num
            ? map['actualQuantity'].toInt()
            : int.tryParse(map['actualQuantity']?.toString() ?? ''));
    
    plu = map['plu']?.toString();
    measureId = map['measureId']?.toString();
    employeeId = map['employeeId']?.toString();
    branchId = map['branchId']?.toString();
    companyId = map['companyId']?.toString();
  }

  Map<String, dynamic> toMap() {
    return {
      'menuProductItemId': menuProductItemId,
      'parentItemId': parentItemId,
      'productId': productId,
      'matrixCode': matrixCode,
      'rItemMatrixId': rItemMatrixId,
      'matrixCodeName': matrixCodeName,
      'matrixSku': matrixSku,
      'isMust': isMust,
      'quantity': quantity,
      'actualQuantity': actualQuantity,
      'plu': plu,
      'measureId': measureId,
      'employeeId': employeeId,
      'branchId': branchId,
      'companyId': companyId,
    };
  }
}

