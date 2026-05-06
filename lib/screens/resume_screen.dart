import 'package:flutter/material.dart';

import '../app_theme.dart';

class ResumeScreen extends StatelessWidget {
  final Map<String, dynamic> resumeData;

  const ResumeScreen({super.key, required this.resumeData});

  void _downloadResume(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mobile PDF export can be added with a PDF package.'),
        backgroundColor: AppTheme.secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final personal = resumeData['personal'] as Map<String, dynamic>;
    final education = resumeData['education'] as Map<String, dynamic>;
    final skills = List<String>.from(resumeData['skills']);
    final career = resumeData['career'].toString();
    final objective = resumeData['objective'].toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume preview'),
        actions: const [ThemeToggleButton()],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              color: AppTheme.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    personal['name'].toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    career,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${personal['email']}  |  ${personal['phone']}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Objective',
              child: Text(
                objective,
                style: TextStyle(
                  color: AppTheme.text(context),
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Education',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${education['degree']} in ${education['stream']}',
                    style: TextStyle(
                      color: AppTheme.text(context),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${education['college']} - ${education['year']}',
                    style: TextStyle(color: AppTheme.muted(context)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Marks: ${education['marks']}%',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Skills',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: skills.map((skill) => Chip(label: Text(skill))).toList(),
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Project',
              child: Text(
                'AI-Based Career Guidance System using Flutter, Flask, and machine learning for personalized career prediction.',
                style: TextStyle(
                  color: AppTheme.text(context),
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () => _downloadResume(context),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export resume'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppTheme.text(context),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
