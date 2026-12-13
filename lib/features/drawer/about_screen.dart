import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About AttendRA')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/attendra_icon.png',
                  width: 88,
                  height: 88,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppConstants.appName,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              AppConstants.appTagline,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text('Version ${AppConstants.appVersion}'),
            const SizedBox(height: 16),
            const Text(
              'AttendRA is an offline-first Smart Attendance & Semester Planner built for engineering students. '
              'It generates your semester calendar from your academic schedule and timetable, tracks actual conducted classes, '
              'simulates what-if scenarios without altering real data, stores lecture journals and proof attachments locally, '
              'and exports PDF/XLSX/CSV reports.',
            ),
          ],
        ),
      ),
    );
  }
}
