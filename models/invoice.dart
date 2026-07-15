
class Invoice {
  final InvoiceInfo info;
  final List<InvoiceItem> items;

  const Invoice({
    required this.info,
    required this.items,
  });
}

class InvoiceInfo {
  final String description;
  final String number;
  final DateTime date;
  final DateTime dueDate;

  const InvoiceInfo({
    required this.description,
    required this.number,
    required this.date,
    required this.dueDate,
  });
}

class InvoiceItem {
  final String name;
  final int quantity;
  final double unitPrice;

  const InvoiceItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });
}