import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/models/daily_distance.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class KmReportPdfService {
  static Future<void> generate({required String deviceName, required List<DailyDistance> data}) async {
    final bytes = await build(deviceName: deviceName, data: data);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  static Future<Uint8List> build({required String deviceName, required List<DailyDistance> data}) async {
    final pdf = pw.Document();
    final copy = AppCopy.current;
    final regular = pw.Font.ttf(await rootBundle.load('assets/branding/DejaVuSans.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/branding/DejaVuSans-Bold.ttf'));
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 16),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(AppIdentity.name, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text(copy.mileageReport, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text(copy.vehicleLabel(deviceName)),
            ],
          ),
        ),
        build: (_) => [
          pw.TableHelper.fromTextArray(
            headers: [copy.date, 'km'],
            data: data.map((item) => [AppCopy.date(item.day), AppCopy.number(item.km, 2)]).toList(),
          ),
        ],
      ),
    );
    return pdf.save();
  }
}
