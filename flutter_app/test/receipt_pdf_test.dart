import 'dart:convert';

import 'package:altra_admin/services/receipt_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates a valid branded sample order receipt PDF', () async {
    final bytes = await ReceiptPdf.buildOrder(
      orderId: '#AL-2841',
      customer: 'Neema M.',
      item: 'Mishkaki platter',
      total: 'TZS 28,000',
      status: 'Preparing',
      time: '18:42',
    );

    expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });
}
