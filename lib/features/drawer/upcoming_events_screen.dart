import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/providers/app_providers.dart';

class UpcomingEventsScreen extends ConsumerWidget {
  const UpcomingEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Upcoming Events')),
        body: const Center(child: Text('No data.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming Events & Holidays')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('Academic Events (${data.academicEvents.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...data.academicEvents.map((ev) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: Icon(
                    Icons.event,
                    color: ev.blocksTeaching
                        ? AppColors.absent
                        : AppColors.academicEvent,
                  ),
                  title: Text(ev.title),
                  subtitle: Text(
                    '${ev.startDate} to ${ev.endDate} • ${ev.category}'
                    '${ev.blocksTeaching ? ' • No Teaching' : ''}',
                  ),
                ),
              )),
          const SizedBox(height: 12),
          Text('Holidays (${data.holidays.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          if (data.holidays.isEmpty)
            const Text('No custom holidays added yet.')
          else
            ...data.holidays.map((h) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    leading: const Icon(Icons.beach_access,
                        color: AppColors.academicEvent),
                    title: Text(h.name),
                    subtitle: Text(h.date),
                  ),
                )),
        ],
      ),
    );
  }
}
