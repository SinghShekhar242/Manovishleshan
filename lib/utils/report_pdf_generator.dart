import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';

class ReportPdfGenerator {
  static Future<File> generate({
    required String userId,
    required int overall,
    required int anxiety,
    required int depression,
    required int stress,
    required String insight,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Mental Health Summary Report',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text('User ID: $userId'),
              pw.Text('Duration: Last 15 days'),
              pw.SizedBox(height: 20),

              pw.Text('Overall Mental Well-Being: $overall%',
                  style: pw.TextStyle(fontSize: 18)),
              pw.SizedBox(height: 10),

              pw.Text('Indicators'),
              pw.Bullet(text: 'Anxiety: $anxiety%'),
              pw.Bullet(text: 'Depression: $depression%'),
              pw.Bullet(text: 'Stress: $stress%'),

              pw.SizedBox(height: 20),
              pw.Text('Insights'),
              pw.Text(insight),

              pw.SizedBox(height: 20),
              pw.Text(
                'Note: This report is a supportive summary and not a medical diagnosis.',
                style: pw.TextStyle(fontSize: 10),
              ),
            ],
          );
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/mental_health_report.pdf');

    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
