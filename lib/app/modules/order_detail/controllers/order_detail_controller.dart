import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../data/models/order_model.dart';
import '../../../services/api_service.dart';
import 'package:node_mobile/app/utils/currency.dart';

class OrderDetailController extends GetxController {
  final order = Rxn<Order>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is int) {
      fetchOrder(args);
    } else if (args is Map) {
      final id = args['id'];
      fetchOrder(id is int ? id : 0);
    } else {
      fetchOrder(0);
    }
  }

  void fetchOrder(int id) async {
    isLoading.value = true;
    try {
      final response = await ApiService.get('/orders/$id');
      final data = response['data'] ?? response;
      order.value = Order.fromMap(data);
    } catch (e) {
      print('Error fetching order: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _rp(double value) {
    return formatRupiah(value);
  }

  Future<void> downloadReceipt() async {
    if (order.value == null) return;
    final o = order.value!;
    final pdf = pw.Document();

    final pageWidth = 80 * 2.83;
    final contentHeight = 100 + (o.items.length * 18);
    final pageHeight = contentHeight * 2.83;

    final accent = PdfColor.fromHex('#111111');

    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat(pageWidth, pageHeight),
      margin: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      build: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Center(
            child: pw.Text('NØDE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, letterSpacing: 5)),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text('ELECTRONICS STORE',
                style: pw.TextStyle(fontSize: 7, letterSpacing: 2, color: PdfColors.grey600)),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text('Jl. Techno No.123, Jakarta  •  0812-3456-7890',
                style: pw.TextStyle(fontSize: 6, color: PdfColors.grey500)),
          ),
          pw.SizedBox(height: 8),
          _solidDivider(),
          pw.SizedBox(height: 8),

          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              children: [
                _row('ORDER NO.', '#${o.id}', bold: true),
                pw.SizedBox(height: 2),
                _row(
                  'TANGGAL',
                  '${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}  ${o.createdAt.hour.toString().padLeft(2, '0')}:${o.createdAt.minute.toString().padLeft(2, '0')}',
                ),
                pw.SizedBox(height: 2),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('STATUS', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: pw.BoxDecoration(
                        color: accent,
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Text(
                        o.status.toUpperCase(),
                        style: pw.TextStyle(fontSize: 6.5, color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 8),
          _sectionTitle('CUSTOMER'),
          pw.SizedBox(height: 3),
          _row('Nama', o.fullName),
          _row('Telepon', o.noHp),
          _row('Alamat', o.alamat),

          pw.SizedBox(height: 8),
          _sectionTitle('DELIVERY & PAYMENT'),
          pw.SizedBox(height: 3),
          _row('Pengiriman', o.deliveryMethod ?? '-'),
          _row('Pembayaran', o.paymentMethod ?? '-'),

          pw.SizedBox(height: 8),
          _sectionTitle('ITEMS'),
          pw.SizedBox(height: 4),
          ...o.items.map((item) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(item.nama,
                              style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold),
                              overflow: pw.TextOverflow.clip),
                        ),
                        pw.Text('x${item.qty}',
                            style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                      ],
                    ),
                    pw.SizedBox(height: 1),
                    pw.Align(
                      alignment: pw.Alignment.centerRight,
                      child: pw.Text(_rp(item.subtotal),
                          style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
              )),

          pw.SizedBox(height: 4),
          _dashedDivider(),
          pw.SizedBox(height: 6),

          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('Biaya Kirim', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
            pw.Text(_rp(o.shippingCost), style: pw.TextStyle(fontSize: 7)),
          ]),
          pw.SizedBox(height: 4),

          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: pw.BoxDecoration(
              color: accent,
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('TOTAL',
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 1)),
                pw.Text(_rp(o.totalHarga),
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              ],
            ),
          ),

          pw.SizedBox(height: 6),
          _solidDivider(),
          pw.SizedBox(height: 4),

          pw.Center(
            child: pw.Text('Terima kasih sudah berbelanja di',
                style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
          ),
          pw.Center(
            child: pw.Text('NØDE',
                style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: 2)),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text('www.nodestore.com',
                style: pw.TextStyle(fontSize: 5.5, color: PdfColors.grey500)),
          ),
        ],
      ),
    ));

    final bytes = await pdf.save();
    Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  pw.Widget _sectionTitle(String title) {
    return pw.Row(
      children: [
        pw.Container(width: 3, height: 9, color: PdfColors.grey800),
        pw.SizedBox(width: 4),
        pw.Text(title,
            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, letterSpacing: 1)),
      ],
    );
  }

  pw.Widget _solidDivider() {
    return pw.Container(height: 1, color: PdfColors.grey800);
  }

  pw.Widget _dashedDivider() {
    return pw.Row(
      children: List.generate(
        40,
        (index) => pw.Expanded(
          child: pw.Container(
            height: 1,
            margin: const pw.EdgeInsets.symmetric(horizontal: 1),
            color: index.isEven ? PdfColors.grey400 : PdfColors.white,
          ),
        ),
      ),
    );
  }

  pw.Widget _row(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          if (label.isNotEmpty)
            pw.Text(label, style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(fontSize: 7, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal),
              textAlign: pw.TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
