import 'package:flutter/material.dart';
import 'package:resturantpos/pages/printing%20page/pdf_api.dart';
import 'package:resturantpos/pages/printing%20page/pdf_invoice_api.dart';

import '../../models/invoice.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/title_widget.dart';
import 'package:resturantpos/constants.dart';

class PdfPage extends StatefulWidget {
  @override
  _PdfPageState createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kBlackColor,
    appBar: AppBar(
      title: Text("pdf"),
      centerTitle: true,
    ),
    body: Container(
      padding: EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TitleWidget(
              icon: Icons.picture_as_pdf,
              text: 'Generate Invoice',
            ),
            const SizedBox(height: 48),
            ButtonWidget(
              text: 'Invoice PDF',
              onClicked: () async {
                final date = DateTime.now();
                final dueDate = date.add(Duration(days: 7));
                final invoice = Invoice(
                  info: InvoiceInfo(
                    date: date,
                    dueDate: dueDate,
                    description: 'My description...',
                    number: '${DateTime.now().year}-9999',
                  ),
                  items: [
                    InvoiceItem(
                      name: 'Coffee',
                      quantity: 3,
                      unitPrice: 5.99,
                    ),
                    InvoiceItem(
                      name: 'Water',
                      quantity: 8,
                      unitPrice: 0.99,
                    ),
                    InvoiceItem(
                      name: 'Orange',
                      quantity: 3,
                      unitPrice: 2.99,
                    ),
                    InvoiceItem(
                      name: 'Apple',
                      quantity: 8,
                      unitPrice: 3.99,
                    ),
                    InvoiceItem(
                      name: 'Mango',
                      quantity: 1,
                      unitPrice: 1.59,
                    ),
                    InvoiceItem(
                      name: 'Blue Berries',
                      quantity: 5,
                      unitPrice: 0.99,
                    ),
                    InvoiceItem(
                      name: 'Lemon',
                      quantity: 4,
                      unitPrice: 1.29,
                    ),
                  ],
                );

                final pdfFile = await PdfInvoiceApi.generate(invoice);
                PdfApi.openFile(pdfFile);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
