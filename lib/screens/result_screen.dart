import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'chatbot_screen.dart';
import 'resume_form_screen.dart';

class ResultScreen extends StatelessWidget {
  final List<Map<String, dynamic>> predictions;
  final Map<String, dynamic> userInput;

  const ResultScreen({
    super.key,
    required this.predictions,
    required this.userInput,
  });

  Color _careerColor(int index) {
    const colors = [AppTheme.primary, AppTheme.secondary, Color(0xFF7C3AED)];
    return colors[index.clamp(0, colors.length - 1)];
  }

  IconData _careerIcon(String career) {
    final c = career.toLowerCase();
    if (c.contains('data')) return Icons.bar_chart_rounded;
    if (c.contains('ai') || c.contains('ml')) return Icons.psychology_rounded;
    if (c.contains('web')) return Icons.web_rounded;
    if (c.contains('cloud')) return Icons.cloud_rounded;
    if (c.contains('security')) return Icons.security_rounded;
    if (c.contains('mobile')) return Icons.phone_android_rounded;
    if (c.contains('database')) return Icons.storage_rounded;
    return Icons.work_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final topCareer =
        predictions.isNotEmpty ? predictions.first['career'].toString() : '';
    final skills = List<String>.from(userInput['skills']);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction result'),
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
                  const Icon(Icons.emoji_events_rounded,
                      color: Colors.white, size: 30),
                  const SizedBox(height: 14),
                  const Text(
                    'Best career match',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topCareer,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  if (predictions.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      '${predictions.first['match_percent']}% profile match',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Top matches',
              style: TextStyle(
                color: AppTheme.text(context),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            ...predictions.asMap().entries.map((entry) {
              final index = entry.key;
              final pred = entry.value;
              final career = pred['career'].toString();
              final percent = (pred['match_percent'] as num).toDouble();
              final color = _careerColor(index);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child:
                                Icon(_careerIcon(career), color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '#${index + 1} $career',
                                  style: TextStyle(
                                    color: AppTheme.text(context),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${percent.toStringAsFixed(1)}% match',
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(
                        value: percent / 100,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(99),
                        backgroundColor: color.withOpacity(0.12),
                        color: color,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your profile',
                    style: TextStyle(
                      color: AppTheme.text(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ProfileLine(
                    icon: Icons.school_rounded,
                    label: 'Education',
                    value: '${userInput['degree']} - ${userInput['stream']}',
                  ),
                  _ProfileLine(
                    icon: Icons.interests_rounded,
                    label: 'Interest',
                    value: userInput['interest'].toString(),
                  ),
                  _ProfileLine(
                    icon: Icons.bar_chart_rounded,
                    label: 'Marks',
                    value: '${userInput['marks']}%',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: skills
                        .map((skill) => Chip(label: Text(skill)))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatbotScreen()),
              ),
              icon: const Icon(Icons.chat_bubble_rounded),
              label: Text('Ask chatbot about $topCareer'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ResumeFormScreen(
                    career: topCareer,
                    skills: skills,
                    degree: userInput['degree'],
                    stream: userInput['stream'],
                    marks: userInput['marks'],
                  ),
                ),
              ),
              icon: const Icon(Icons.description_rounded),
              label: const Text('Build my resume'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 18),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: TextStyle(
              color: AppTheme.muted(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppTheme.text(context),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
