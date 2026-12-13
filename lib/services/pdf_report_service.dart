import 'dart:io';
import 'dart:typed_data';

import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class PdfReportService {
  const PdfReportService._();

  static String _asciiSafe(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();
    return cleaned.isEmpty ? '-' : cleaned;
  }

  static Future<File> generateContractorReport({
    required int year,
    required int month,
    required String workerName,
    required WageType wageType,
    required double baseRate,
    required double otRate,
    required MonthlyBasis monthlyBasis,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
    required List<AttendanceEntry> monthEntries,
    required MonthlySalarySummary summary,
  }) async {
    final pdf = pw.Document();
    final monthTitle = AppDateUtils.formatMonthYear(year, month, hindi: false);
    final sorted = List<AttendanceEntry>.from(monthEntries)
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));

    final proofItems = <({String dateLabel, Uint8List bytes})>[];
    for (final entry in sorted) {
      for (final path in entry.photoPaths) {
        final file = File(path);
        if (!file.existsSync()) continue;
        try {
          final bytes = await file.readAsBytes();
          proofItems.add((
            dateLabel: '${entry.dateKey} (${entry.status.shortCode})',
            bytes: bytes,
          ));
        } catch (_) {
          // Skip unreadable image file gracefully.
        }
      }
    }

    final displayWorker = workerName.trim().isEmpty
        ? 'Worker'
        : _asciiSafe(workerName);
    final wageDesc = wageType == WageType.daily
        ? 'Daily Wage: ${AppFormatters.formatAsciiInr(baseRate)}/day'
        : 'Monthly Salary: ${AppFormatters.formatAsciiInr(baseRate)}/mo '
              '(${SalaryCalculator.divisorForMonth(basis: monthlyBasis, year: year, month: month)}d)';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'LEBAR BOOK - HAJIRI & OT REPORT',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
                pw.Text(
                  monthTitle,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey800,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Divider(color: PdfColors.grey300, thickness: 0.7),
            pw.SizedBox(height: 6),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Made with Lebar Book App (Offline Ledger)',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          ],
        ),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Worker: $displayWorker',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'OT Rate: ${AppFormatters.formatAsciiInr(otRate)}/hr'
                      '${otRateMode.shortBadge.isNotEmpty ? ' (${otRateMode.shortBadge} / ${AppFormatters.formatHours(shiftHours)} shift)' : ''}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  wageDesc,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey800,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            context: context,
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            headers: const [
              'Present (P)',
              'Paid Off (PH)',
              'Half Day (HD)',
              'Absent (A)',
              'Total Days',
              'Total OT',
            ],
            data: [
              [
                '${summary.presentDays}',
                '${summary.paidHolidays}',
                '${summary.halfDays}',
                '${summary.absentDays}',
                summary.equivalentDays.toStringAsFixed(1),
                AppFormatters.formatHours(summary.totalOtHours),
              ],
            ],
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            context: context,
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey800,
            ),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            headers: const [
              'Base Wage',
              'OT Pay',
              'Gross Earned',
              'Advance Taken',
              'Net Payable',
            ],
            data: [
              [
                AppFormatters.formatAsciiInr(summary.basePay),
                AppFormatters.formatAsciiInr(summary.otPay),
                AppFormatters.formatAsciiInr(summary.grossEarnings),
                AppFormatters.formatAsciiInr(summary.totalAdvance),
                AppFormatters.formatAsciiInr(summary.netPayable),
              ],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Daily Attendance Log (${sorted.length} entries)',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (sorted.isEmpty)
            pw.Text(
              'No attendance records for $monthTitle.',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            )
          else
            pw.TableHelper.fromTextArray(
              context: context,
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey800,
              ),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              oddRowDecoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
              ),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              columnWidths: {
                0: const pw.FlexColumnWidth(1.4),
                1: const pw.FlexColumnWidth(0.9),
                2: const pw.FlexColumnWidth(0.9),
                3: const pw.FlexColumnWidth(1.2),
                4: const pw.FlexColumnWidth(1.3),
                5: const pw.FlexColumnWidth(2.2),
              },
              headers: const [
                'Date',
                'Status',
                'OT',
                'Advance',
                'Earned',
                'Note / Proof',
              ],
              data: [
                for (final e in sorted)
                  () {
                    final b = SalaryCalculator.breakdownForEntry(
                      entry: e,
                      fallbackWageType: wageType,
                      fallbackBaseRate: baseRate,
                      fallbackOtRate: otRate,
                      monthlyBasis: monthlyBasis,
                      otRateMode: otRateMode,
                      shiftHours: shiftHours,
                    );
                    return [
                      e.dateKey,
                      e.status.shortCode,
                      e.otHours > 0
                          ? AppFormatters.formatHours(e.otHours)
                          : '-',
                      e.advanceAmount > 0
                          ? AppFormatters.formatAsciiInr(e.advanceAmount)
                          : '-',
                      AppFormatters.formatAsciiInr(b.grossEarnings),
                      '${e.note.trim().isEmpty ? '' : '${_asciiSafe(e.note)} '}'
                              '${e.photoPaths.isNotEmpty ? '[${e.photoPaths.length} photo]' : ''}'
                          .trim(),
                    ];
                  }(),
              ],
            ),
          if (proofItems.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'Timestamped Photo Proofs (${proofItems.length})',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final item in proofItems)
                  pw.Container(
                    width: 245,
                    padding: const pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColors.grey300,
                        width: 0.6,
                      ),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Image(
                          pw.MemoryImage(item.bytes),
                          height: 150,
                          fit: pw.BoxFit.cover,
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          item.dateLabel,
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    final tmpDir = await getTemporaryDirectory();
    final safeMonth = '${year}_${month.toString().padLeft(2, '0')}';
    final file = File('${tmpDir.path}/lebar_book_report_$safeMonth.pdf');
    await file.writeAsBytes(await pdf.save(), flush: true);
    return file;
  }

  static Future<void> sharePdf(File pdfFile, {required String title}) async {
    await Share.shareXFiles(
      [XFile(pdfFile.path, mimeType: 'application/pdf')],
      subject: title,
      text: title,
    );
  }
}
