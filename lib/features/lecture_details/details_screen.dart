import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../data/models/lecture_with_details.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/status_badge.dart';
import 'lecture_detail_editor_sheet.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenExport;

  const DetailsScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onOpenExport,
  });

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String? _subjectFilter;
  AttendanceStatus? _statusFilter;
  List<LectureWithDetails> _results = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final session = ref.read(appDataProvider).value?.activeSession;
    if (session == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    final rows = await ref.read(repositoryProvider).queryLecturesWithDetails(
          sessionId: session.id,
          searchQuery: _searchCtrl.text,
          subjectId: _subjectFilter,
          statusFilter: _statusFilter,
        );
    if (mounted) {
      setState(() {
        _results = rows;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(appDataProvider);

    // Refresh search whenever appData updates
    ref.listen(appDataProvider, (_, __) => _runSearch());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Lecture Journal & Proof',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Export / Share',
            onPressed: widget.onOpenExport,
          ),
        ],
      ),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (data) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => _runSearch(),
                  decoration: InputDecoration(
                    hintText:
                        'Search date, subject, code, status, reason, notes, file...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _runSearch();
                            },
                          )
                        : null,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    DropdownButton<String?>(
                      value: data.activeSubjects
                              .any((s) => s.id == _subjectFilter)
                          ? _subjectFilter
                          : null,
                      hint: const Text('All Subjects'),
                      underline: const SizedBox.shrink(),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Subjects'),
                        ),
                        ...data.activeSubjects.map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.shortName),
                            )),
                      ],
                      onChanged: (v) {
                        setState(() => _subjectFilter = v);
                        _runSearch();
                      },
                    ),
                    const SizedBox(width: 8),
                    ...AttendanceStatus.values.map((st) {
                      final selected = _statusFilter == st;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(st.value,
                              style: const TextStyle(fontSize: 11)),
                          selected: selected,
                          onSelected: (val) {
                            setState(() => _statusFilter = val ? st : null);
                            _runSearch();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _results.isEmpty
                        ? const Center(
                            child: Text('No matching lecture records found.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _results.length,
                            itemBuilder: (context, idx) {
                              final item = _results[idx];
                              return _LectureHistoryCard(
                                item: item,
                                onEdit: () async {
                                  await showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (_) =>
                                        LectureDetailEditorSheet(item: item),
                                  );
                                  _runSearch();
                                },
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LectureHistoryCard extends StatelessWidget {
  final LectureWithDetails item;
  final VoidCallback onEdit;

  const _LectureHistoryCard({required this.item, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final lec = item.lecture;
    final subj = item.subject;
    final det = item.detail;
    final atts = item.attachments;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color(subj.colorValue),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${subj.shortName} (${subj.code}) • ${lec.date}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13.5),
                    ),
                  ),
                  StatusBadge(lecture: lec),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${AppDateUtils.formatTimeRange12h(lec.startTime, lec.endTime)} • ${lec.lectureType.value}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (det != null &&
                  (det.topic.isNotEmpty ||
                      det.description.isNotEmpty ||
                      det.personalNote.isNotEmpty ||
                      det.reasonCategory != null)) ...[
                const SizedBox(height: 6),
                if (det.topic.isNotEmpty)
                  Text('Topic: ${det.topic}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 13)),
                if (det.description.isNotEmpty)
                  Text(det.description, style: const TextStyle(fontSize: 12.5)),
                if (det.personalNote.isNotEmpty)
                  Text('Note: ${det.personalNote}',
                      style: const TextStyle(
                          fontSize: 12, fontStyle: FontStyle.italic)),
                if (det.reasonCategory != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Chip(
                      label: Text('Reason: ${det.reasonCategory}',
                          style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
              if (atts.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: atts
                      .map((a) => Chip(
                            avatar: Icon(
                              a.fileType == 'pdf'
                                  ? Icons.picture_as_pdf
                                  : Icons.image,
                              size: 14,
                            ),
                            label: Text(a.fileName,
                                style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Updated: ${lec.updatedAt.substring(0, 16).replaceFirst('T', ' ')}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tap to edit / attach',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
