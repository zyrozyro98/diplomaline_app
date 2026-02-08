import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportService {
  static Future<void> generateExcelReport({
    required String reportTitle,
    required List<String> headers,
    required List<List<String>> data,
    required String fileName,
  }) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel[reportTitle];

    // Add Headers
    sheetObject.appendRow(headers.map((h) => TextCellValue(h)).toList());

    // Add Data
    for (var row in data) {
      sheetObject.appendRow(row.map((cell) => TextCellValue(cell)).toList());
    }

    // Save
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/$fileName.xlsx";
    final fileBytes = excel.save();

    if (fileBytes != null) {
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);

      await Share.shareXFiles([XFile(path)], text: reportTitle);
    }
  }

  // Legacy wrapper for backward compatibility if needed, or update call sites
  static Future<void> generateDailyReport({
    required String date,
    required List<Map<String, dynamic>> records,
  }) async {
    final headers = [
      'اسم الطالب / المصدر',
      'الجامعة / القسم',
      'الحالة / القيمة',
      'التوقيت',
    ];
    final data = records
        .map(
          (r) => [
            r['name']?.toString() ?? '',
            r['university']?.toString() ?? '',
            r['status']?.toString() ?? '',
            r['time']?.toString() ?? '',
          ],
        )
        .toList();

    await generateExcelReport(
      reportTitle: 'Daily Report $date',
      headers: headers,
      data: data,
      fileName: 'Daily_Report_$date',
    );
  }
}
