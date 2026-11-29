import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Creates and shares a polished, print-ready demo order receipt.
class ReceiptPdf {
  ReceiptPdf._();

  static Future<Uint8List> buildOrder({
    required String orderId,
    required String customer,
    required String item,
    required String total,
    required String status,
    required String time,
  }) async {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final date = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final document = pw.Document(
      title: 'Altra Studio receipt $orderId',
      author: 'Altra Studio demo',
      subject: 'Sample restaurant order receipt',
    );

    final orange = PdfColor.fromHex('#F15B2A');
    final ink = PdfColor.fromHex('#25211D');
    final muted = PdfColor.fromHex('#7C766E');
    final paper = PdfColor.fromHex('#FFF9F2');
    final line = PdfColor.fromHex('#EEE7DE');

    document.addPage(pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(32),
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: ink,
              borderRadius: pw.BorderRadius.circular(16),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 38,
                  height: 38,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    color: orange,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text('A', style: pw.TextStyle(color: PdfColors.white, fontSize: 22, fontWeight: pw.FontWeight.bold)),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('altra', style: pw.TextStyle(color: PdfColors.white, fontSize: 22, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 3),
                      pw.Text('RESTAURANT STUDIO  |  DAR ES SALAAM', style: pw.TextStyle(color: PdfColor.fromHex('#F6B08E'), fontSize: 7, letterSpacing: 1.1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),
          pw.Text('ORDER RECEIPT', style: pw.TextStyle(color: orange, fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: 1.5)),
          pw.SizedBox(height: 5),
          pw.Text('Thank you for choosing Altra.', style: pw.TextStyle(color: ink, fontSize: 19, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 17),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(color: paper, borderRadius: pw.BorderRadius.circular(12)),
            child: pw.Column(children: [
              _detailRow('Order reference', orderId, ink, muted),
              pw.SizedBox(height: 9),
              _detailRow('Date - EAT', '$date - $time', ink, muted),
              pw.SizedBox(height: 9),
              _detailRow('Customer', customer, ink, muted),
              pw.SizedBox(height: 9),
              _detailRow('Order status', status, ink, muted),
            ]),
          ),
          pw.SizedBox(height: 22),
          pw.Text('YOUR ORDER', style: pw.TextStyle(color: muted, fontSize: 8, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2)),
          pw.SizedBox(height: 10),
          pw.Container(height: 1, color: line),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 13),
            child: pw.Row(children: [
              pw.Expanded(child: pw.Text(item, style: pw.TextStyle(color: ink, fontSize: 11, fontWeight: pw.FontWeight.bold))),
              pw.Text(total, style: pw.TextStyle(color: ink, fontSize: 11, fontWeight: pw.FontWeight.bold)),
            ]),
          ),
          pw.Container(height: 1, color: line),
          pw.SizedBox(height: 12),
          _amountRow('Subtotal', total, muted, ink),
          pw.SizedBox(height: 8),
          _amountRow('Delivery', 'TZS 0', muted, ink),
          pw.SizedBox(height: 12),
          pw.Container(height: 1.4, color: ink),
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 13),
            child: _amountRow('ORDER TOTAL', total, ink, orange, bold: true),
          ),
          pw.Spacer(),
          pw.Container(
            padding: const pw.EdgeInsets.all(13),
            decoration: pw.BoxDecoration(color: paper, borderRadius: pw.BorderRadius.circular(10)),
            child: pw.Column(children: [
              pw.Text('ASANTE SANA', style: pw.TextStyle(color: orange, fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: 1.5)),
              pw.SizedBox(height: 5),
              pw.Text('We hope every bite brings a little joy.', textAlign: pw.TextAlign.center, style: pw.TextStyle(color: ink, fontSize: 9)),
            ]),
          ),
          pw.SizedBox(height: 12),
          pw.Text('DEMO RECEIPT - SAMPLE DATA ONLY - NOT A TAX INVOICE', textAlign: pw.TextAlign.center, style: pw.TextStyle(color: muted, fontSize: 6.5, letterSpacing: .6)),
        ],
      ),
    ));

    return document.save();
  }

  static Future<void> shareOrder({
    required String orderId,
    required String customer,
    required String item,
    required String total,
    required String status,
    required String time,
  }) async {
    final bytes = await buildOrder(orderId: orderId, customer: customer, item: item, total: total, status: status, time: time);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'altra-receipt-${orderId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '-')}.pdf',
    );
  }

  static pw.Widget _detailRow(String label, String value, PdfColor ink, PdfColor muted) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(color: muted, fontSize: 8)),
          pw.SizedBox(width: 10),
          pw.Expanded(child: pw.Text(value, textAlign: pw.TextAlign.right, style: pw.TextStyle(color: ink, fontSize: 8, fontWeight: pw.FontWeight.bold))),
        ],
      );

  static pw.Widget _amountRow(String label, String value, PdfColor labelColor, PdfColor valueColor, {bool bold = false}) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(color: labelColor, fontSize: bold ? 10 : 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          pw.Text(value, style: pw.TextStyle(color: valueColor, fontSize: bold ? 13 : 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ],
      );
}
