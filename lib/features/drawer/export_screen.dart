import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilities/date_utils.dart';
import '../../services/attendance_engine.dart';
import '../../services/backup_service.dart';
import '../../services/export_service.dart';
import '../../shared/providers/app_providers.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  String? _startDate;
  String? _endDate;
  String? _subjectId;
  bool _includeDescriptions = true;
  bool _includeReasons = true;
  bool _includeAttachments = true;
  bool _includeSummary = true;
  bool _exporting = false;
  final ExportService _exportService = ExportService();
  final BackupService _backupService = BackupService();

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider).value;
    final session = data?.activeSession;
    if (data == null || session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Export Attendance')),
        body: const Center(child: Text('No active session.')),
      );
    }

    _startDate ??= session.teachingStartDate;
    _endDate ??= session.teachingEndDate;

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Share')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          ListTile(
            title: const Text('Start Date'),
            subtitle: Text(_startDate!),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: AppDateUtils.fromIsoDate(_startDate!),
                firstDate: DateTime(2025),
                lastDate: DateTime(2030),
              );
              if (d != null) {
                setState(() => _startDate = AppDateUtils.toIsoDate(d));
              }
            },
          ),
          ListTile(
            title: const Text('End Date'),
            subtitle: Text(_endDate!),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: AppDateUtils.fromIsoDate(_endDate!),
                firstDate: DateTime(2025),
                lastDate: DateTime(2030),
              );
              if (d != null) {
                setState(() => _endDate = AppDateUtils.toIsoDate(d));
              }
            },
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: _subjectId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subject Scope'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All Subjects'),
              ),
              ...data.activeSubjects.map(
                (s) => DropdownMenuItem<String?>(
                  value: s.id,
                  child: Text('${s.shortName} — ${s.name}'),
                ),
              ),
            ],
            onChanged: (v) => setState(() => _subjectId = v),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Include Descriptions & Notes'),
            value: _includeDescriptions,
            onChanged: (v) => setState(() => _includeDescriptions = v),
          ),
          SwitchListTile(
            title: const Text('Include Reasons'),
            value: _includeReasons,
            onChanged: (v) => setState(() => _includeReasons = v),
          ),
          SwitchListTile(
            title: const Text('Include Attachment Names'),
            value: _includeAttachments,
            onChanged: (v) => setState(() => _includeAttachments = v),
          ),
          SwitchListTile(
            title: const Text('Include Summary'),
            value: _includeSummary,
            onChanged: (v) => setState(() => _includeSummary = v),
          ),
          const SizedBox(height: 16),
          if (_exporting)
            const Center(child: CircularProgressIndicator())
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () => _doExport(ExportFormat.pdf),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Export & Share PDF'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _doExport(ExportFormat.xlsx),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: const Text('Export & Share Excel (XLSX)'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _doExport(ExportFormat.csv),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Export & Share CSV'),
                ),
                const Divider(height: 28),
                Text(
                  'Full App Backup & Restore (Survives Uninstall)',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: _doBackup,
                  icon: const Icon(Icons.archive_outlined),
                  label: const Text('Backup All Data & PDFs (.zip)'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _doRestore,
                  icon: const Icon(Icons.restore_page_outlined),
                  label: const Text('Restore from Backup (.zip)'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _doBackup() async {
    setState(() => _exporting = true);
    try {
      final zip = await _backupService.createBackupZip();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup created: ${zip.path}')),
        );
      }
      await _backupService.shareBackup(zip);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _doRestore() async {
    setState(() => _exporting = true);
    try {
      final ok = await _backupService.restoreBackupFromPicker();
      if (ok) {
        await ref.read(appDataProvider.notifier).refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Backup restored! All data & PDFs loaded.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _doExport(ExportFormat format) async {
    final data = ref.read(appDataProvider).value;
    final session = data?.activeSession;
    if (data == null || session == null) return;

    setState(() => _exporting = true);
    try {
      final items = await ref.read(repositoryProvider).queryLecturesWithDetails(
            sessionId: session.id,
            subjectId: _subjectId,
            startDate: _startDate,
            endDate: _endDate,
          );
      final summary = AttendanceEngine.calculateSummary(
        items.map((e) => e.lecture).toList(),
        thresholds: data.settings.markThresholds,
      );
      final options = ExportOptions(
        startDate: _startDate!,
        endDate: _endDate!,
        subjectId: _subjectId,
        includeDescriptions: _includeDescriptions,
        includeReasons: _includeReasons,
        includeAttachments: _includeAttachments,
        includeSummary: _includeSummary,
      );
      final file = await _exportService.exportToFile(
        format: format,
        items: items,
        options: options,
        summary: summary,
        sessionTitle: 'Sem ${session.semester} (${session.section})',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved: ${file.path}')),
        );
      }
      await _exportService.shareExportedFile(file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}
