import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../core/constants/app_constants.dart';
import '../core/utilities/date_utils.dart';
import '../data/models/lecture_with_details.dart';
import 'attendance_engine.dart';

enum ExportFormat { pdf, csv, xlsx }

class ExportOptions {
  final String startDate;
  final String endDate;
  final String? subjectId;
  final bool includeDescriptions;
  final bool includeReasons;
  final bool includeAttachments;
  final bool includeSummary;

  const ExportOptions({
    required this.startDate,
    required this.endDate,
    this.subjectId,
    this.includeDescriptions = true,
    this.includeReasons = true,
    this.includeAttachments = true,
    this.includeSummary = true,
  });
}

class ExportService {
  static const List<String> headers = [
    'Date',
    'Subject',
    'Subject Code',
    'Time',
    'Scheduled/Extra',
    'Conducted',
    'Attendance',
    'Reason',
    'Description',
    'Attachment',
  ];

  List<List<String>> buildRows(
    List<LectureWithDetails> items,
    ExportOptions options,
  ) {
    final sorted = [...items]..sort((a, b) {
        final c = a.lecture.date.compareTo(b.lecture.date);
        return c != 0 ? c : a.lecture.startTime.compareTo(b.lecture.startTime);
      });
    final rows = <List<String>>[];
    for (final item in sorted) {
      final lec = item.lecture;
      final subj = item.subject;
      final det = item.detail;
      final atts = item.attachments;

      final descParts = <String>[];
      if (options.includeDescriptions && det != null) {
        if (det.topic.isNotEmpty) descParts.add('Topic: ${det.topic}');
        if (det.description.isNotEmpty) descParts.add(det.description);
        if (det.personalNote.isNotEmpty) {
          descParts.add('Note: ${det.personalNote}');
        }
      }

      rows.add([
        lec.date,
        subj.shortName,
        subj.code,
        AppDateUtils.formatTimeRange12h(lec.startTime, lec.endTime),
        lec.lectureType.value,
        lec.conducted && !lec.isCancelled ? 'YES' : 'NO',
        lec.attendanceStatus.value,
        options.includeReasons ? (det?.reasonCategory ?? '') : '',
        descParts.join(' | '),
        options.includeAttachments
            ? atts.map((a) => a.fileName).join(', ')
            : '',
      ]);
    }
    return rows;
  }

  String generateCsvString(
    List<LectureWithDetails> items,
    ExportOptions options,
    AttendanceSummary summary,
  ) {
    final data = <List<dynamic>>[headers, ...buildRows(items, options)];
    if (options.includeSummary) {
      data.add([]);
      data.add(['SUMMARY']);
      data.add(['Scheduled by TT', summary.scheduledByTimetable]);
      data.add(['Extra Lectures', summary.extraCount]);
      data.add(['Actually Conducted', summary.conductedCount]);
      data.add(['Present', summary.presentCount]);
      data.add(['Absent', summary.absentCount]);
      data.add(['Pending', summary.pendingCount]);
      data.add([
        'Attendance %',
        summary.attendancePercentage?.toStringAsFixed(2) ?? 'No data'
      ]);
      data.add(['Marks (out of 5)', summary.marks]);
    }
    return const CsvEncoder().convert(data);
  }

  List<int> generateXlsxBytes(
    List<LectureWithDetails> items,
    ExportOptions options,
    AttendanceSummary summary,
  ) {
    final excel = Excel.createExcel();
    final sheet = excel['Attendance'];
    excel.setDefaultSheet('Attendance');

    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());
    for (final row in buildRows(items, options)) {
      sheet.appendRow(row.map((c) => TextCellValue(c)).toList());
    }

    if (options.includeSummary) {
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([TextCellValue('SUMMARY')]);
      sheet.appendRow([
        TextCellValue('Scheduled by TT'),
        IntCellValue(summary.scheduledByTimetable)
      ]);
      sheet.appendRow([
        TextCellValue('Extra Lectures'),
        IntCellValue(summary.extraCount)
      ]);
      sheet.appendRow([
        TextCellValue('Actually Conducted'),
        IntCellValue(summary.conductedCount)
      ]);
      sheet.appendRow([
        TextCellValue('Present'),
        IntCellValue(summary.presentCount)
      ]);
      sheet.appendRow([
        TextCellValue('Absent'),
        IntCellValue(summary.absentCount)
      ]);
      sheet.appendRow([
        TextCellValue('Pending'),
        IntCellValue(summary.pendingCount)
      ]);
      sheet.appendRow([
        TextCellValue('Attendance %'),
        TextCellValue(
            summary.attendancePercentage?.toStringAsFixed(2) ?? 'No data')
      ]);
      sheet.appendRow([
        TextCellValue('Marks (out of 5)'),
        IntCellValue(summary.marks)
      ]);
    }

    return excel.encode() ?? <int>[];
  }

  Future<List<int>> generatePdfBytes(
    List<LectureWithDetails> items,
    ExportOptions options,
    AttendanceSummary summary, {
    required String sessionTitle,
  }) async {
    final doc = pw.Document();
    final rows = buildRows(items, options);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('${AppConstants.appName} Attendance Report',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.Text('$sessionTitle (${options.startDate} to ${options.endDate})',
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
          if (options.includeSummary) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  pw.Text('Scheduled: ${summary.scheduledByTimetable}'),
                  pw.Text('Extra: ${summary.extraCount}'),
                  pw.Text('Conducted: ${summary.conductedCount}'),
                  pw.Text('Present: ${summary.presentCount}'),
                  pw.Text('Absent: ${summary.absentCount}'),
                  pw.Text('Pending: ${summary.pendingCount}'),
                  pw.Text(
                      'Attendance: ${summary.attendancePercentage?.toStringAsFixed(2) ?? "N/A"}%'),
                  pw.Text('Marks: ${summary.marks}/5'),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
          ],
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
            cellStyle: const pw.TextStyle(fontSize: 7.5),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    return doc.save();
  }

  Future<File> exportToFile({
    required ExportFormat format,
    required List<LectureWithDetails> items,
    required ExportOptions options,
    required AttendanceSummary summary,
    required String sessionTitle,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(dir.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final String ext;
    switch (format) {
      case ExportFormat.pdf:
        ext = 'pdf';
        break;
      case ExportFormat.csv:
        ext = 'csv';
        break;
      case ExportFormat.xlsx:
        ext = 'xlsx';
        break;
    }

    final file = File(p.join(exportDir.path, 'AttendRA_Report_$stamp.$ext'));
    switch (format) {
      case ExportFormat.csv:
        final content = generateCsvString(items, options, summary);
        await file.writeAsString(content);
        break;
      case ExportFormat.xlsx:
        final bytes = generateXlsxBytes(items, options, summary);
        await file.writeAsBytes(bytes, flush: true);
        break;
      case ExportFormat.pdf:
        final bytes = await generatePdfBytes(
          items,
          options,
          summary,
          sessionTitle: sessionTitle,
        );
        await file.writeAsBytes(bytes, flush: true);
        break;
    }
    return file;
  }

  Future<void> shareExportedFile(File file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'AttendRA Attendance Report',
      ),
    );
  }
}
