import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../api_config.dart';
import '../app_theme.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  String? _selectedDegree;
  String? _selectedStream;
  String? _selectedInterest;
  double _marks = 70;
  final List<String> _selectedSkills = [];
  bool _isLoading = false;

  final List<String> _degrees = [
    'BTech',
    'BE',
    'MTech',
    'MCA',
    'MSc',
    'BCA',
    'BSc',
    'BCom',
    'BBA',
    'BA',
    'Diploma',
    'PGDCA',
  ];
  final List<String> _streams = [
    'CSE',
    'CS',
    'IT',
    'ECE',
    'EEE',
    'AI and DS',
    'AIML',
    'Data Science',
    'Cybersecurity',
    'Cloud Computing',
    'Software Engineering',
    'Information Security',
    'Computer Applications',
    'Computer Engineering',
    'Computer Science',
    'Information Technology',
    'Information Systems',
    'Web Development',
    'Mobile Development',
    'Database Systems',
    'Embedded Systems',
    'Electronics',
    'Mechanical',
    'Civil',
    'Mathematics',
    'Physics',
    'Statistics',
    'Business Analytics',
    'Finance Analytics',
    'Operations Analytics',
    'Digital Business',
    'E-Commerce',
    'Economics',
    'Design',
    'Data Analytics',
    'Networking',
  ];
  final List<String> _interests = [
    'Analytics',
    'Development',
    'Security',
    'Design',
    'Infrastructure',
    'Hardware',
    'Database',
  ];

  final Map<String, List<String>> _skillGroups = {
    'Programming': [
      'Python',
      'Java',
      'C',
      'C++',
      'JavaScript',
      'TypeScript',
      'Dart',
      'Kotlin',
      'Swift',
      'Go',
      'Rust',
      'PHP',
      'R',
    ],
    'Data & AI': [
      'ML',
      'Machine Learning',
      'Deep Learning',
      'AI',
      'SQL',
      'Statistics',
      'Pandas',
      'NumPy',
      'Scikit',
      'TensorFlow',
      'PyTorch',
      'NLP',
      'Transformers',
      'MLOps',
      'MLflow',
      'BigData',
      'Spark',
      'Airflow',
      'ETL',
      'Data Visualization',
      'Power BI',
      'Tableau',
      'Excel',
    ],
    'Web & Apps': [
      'HTML',
      'CSS',
      'React',
      'Next.js',
      'Angular',
      'Vue',
      'Node',
      'Node.js',
      'Flutter',
      'Firebase',
      'Android',
      'iOS',
      'React Native',
      'Tailwind',
    ],
    'Cloud & Backend': [
      'AWS',
      'Azure',
      'GCP',
      'Docker',
      'Kubernetes',
      'Terraform',
      'Linux',
      'DevOps',
      'CI/CD',
      'REST',
      'REST APIs',
      'GraphQL',
      'Django',
      'Flask',
      'FastAPI',
      'Spring Boot',
      'Microservices',
    ],
    'Security & Networks': [
      'Networking',
      'Cybersecurity',
      'Security',
      'Ethical Hacking',
      'Penetration Testing',
      'Pen Testing',
      'OWASP',
      'Kali',
      'Nmap',
      'SIEM',
      'SOC',
      'Firewall',
      'Cryptography',
      'Forensics',
      'IAM',
      'Compliance',
      'CCNA',
    ],
    'Design & Hardware': [
      'Figma',
      'UI/UX',
      'UX Research',
      'Wireframe',
      'Prototyping',
      'Accessibility',
      'Embedded C',
      'Embedded',
      'IoT',
      'Microcontrollers',
      'RTOS',
      'VLSI',
      'FPGA',
      'PCB',
      'Arduino',
      'Raspberry Pi',
      'Robotics',
      'SCADA',
    ],
    'Databases & Tools': [
      'MySQL',
      'PostgreSQL',
      'Oracle',
      'MongoDB',
      'NoSQL',
      'Redis',
      'DBA',
      'Backup',
      'Indexing',
      'Tuning',
      'Git',
      'Jenkins',
      'GitLab',
      'PowerBI',
    ],
  };

  Future<void> _submit() async {
    if (_selectedDegree == null ||
        _selectedStream == null ||
        _selectedInterest == null ||
        _selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete each section and select at least one skill.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'degree': _selectedDegree,
          'stream': _selectedStream,
          'skills': _selectedSkills,
          'interest': _selectedInterest,
          'marks': _marks.round(),
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            predictions: List<Map<String, dynamic>>.from(data['predictions']),
            userInput: {
              'degree': _selectedDegree!,
              'stream': _selectedStream!,
              'interest': _selectedInterest!,
              'marks': _marks.round(),
              'skills': List<String>.from(_selectedSkills),
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Prediction failed: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (_selectedSkills.contains(skill)) {
        _selectedSkills.remove(skill);
      } else {
        _selectedSkills.add(skill);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career prediction'),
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
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFEFF6FF),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppTheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'These options match the trained ML model, so predictions stay more reliable.',
                      style: TextStyle(
                        color: AppTheme.muted(context),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: 'Education',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Degree'),
                  _ChoiceWrap(
                    options: _degrees,
                    selected: _selectedDegree,
                    onSelected: (value) =>
                        setState(() => _selectedDegree = value),
                  ),
                  const SizedBox(height: 16),
                  _Label('Stream'),
                  _ChoiceWrap(
                    options: _streams,
                    selected: _selectedStream,
                    onSelected: (value) =>
                        setState(() => _selectedStream = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Interest and marks',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Primary interest'),
                  _ChoiceWrap(
                    options: _interests,
                    selected: _selectedInterest,
                    onSelected: (value) =>
                        setState(() => _selectedInterest = value),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _Label('Academic marks'),
                      const Spacer(),
                      Text(
                        '${_marks.round()}%',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _marks,
                    min: 40,
                    max: 100,
                    divisions: 60,
                    label: '${_marks.round()}%',
                    onChanged: (value) => setState(() => _marks = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Skills',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_selectedSkills.length} selected',
                    style: TextStyle(
                      color: AppTheme.muted(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._skillGroups.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label(entry.key),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: entry.value.map((skill) {
                              final selected =
                                  _selectedSkills.contains(skill);
                              return FilterChip(
                                label: Text(skill),
                                selected: selected,
                                onSelected: (_) => _toggleSkill(skill),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _submit,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_isLoading ? 'Predicting...' : 'Predict my career'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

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
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: AppTheme.muted(context),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ChoiceWrap extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _ChoiceWrap({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        return ChoiceChip(
          label: Text(option),
          selected: selected == option,
          onSelected: (_) => onSelected(option),
        );
      }).toList(),
    );
  }
}
