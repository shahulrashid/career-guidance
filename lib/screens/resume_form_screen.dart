import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../api_config.dart';
import '../app_theme.dart';
import 'resume_screen.dart';

class ResumeFormScreen extends StatefulWidget {
  final String? career;
  final List<String>? skills;
  final String? degree;
  final String? stream;
  final int? marks;

  const ResumeFormScreen({
    super.key,
    this.career,
    this.skills,
    this.degree,
    this.stream,
    this.marks,
  });

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _collegeController = TextEditingController();
  final _yearController = TextEditingController();
  final _careerController = TextEditingController();
  final _degreeController = TextEditingController();
  final _streamController = TextEditingController();
  final _marksController = TextEditingController();
  final _skillsController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _careerController.text = widget.career ?? '';
    _degreeController.text = widget.degree ?? '';
    _streamController.text = widget.stream ?? '';
    _marksController.text = widget.marks?.toString() ?? '';
    _skillsController.text = widget.skills?.join(', ') ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _collegeController.dispose();
    _yearController.dispose();
    _careerController.dispose();
    _degreeController.dispose();
    _streamController.dispose();
    _marksController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _buildResume() async {
    if (!_formKey.currentState!.validate()) return;
    final marks = int.tryParse(_marksController.text.trim()) ?? 0;
    final skills = _skillsController.text
        .split(',')
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/resume'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'degree': _degreeController.text.trim(),
          'stream': _streamController.text.trim(),
          'college': _collegeController.text.trim(),
          'year': _yearController.text.trim(),
          'marks': marks,
          'skills': skills,
          'career': _careerController.text.trim(),
        }),
      );

      if (response.statusCode != 200) throw Exception('Server error');
      final data = jsonDecode(response.body);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResumeScreen(resumeData: data['resume']),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Resume generation failed: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _marksValidator(String? value) {
    final requiredMessage = _required(value);
    if (requiredMessage != null) return requiredMessage;
    final marks = int.tryParse(value!.trim());
    if (marks == null || marks < 0 || marks > 100) {
      return 'Enter marks from 0 to 100';
    }
    return null;
  }

  List<String> get _skillPreview {
    final skills = _skillsController.text
        .split(',')
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();
    return skills.isEmpty ? ['Add skills above'] : skills;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Build resume'),
        actions: const [ThemeToggleButton()],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                color: AppTheme.primary,
                child: Text(
                  widget.career == null
                      ? 'Build a resume from your profile'
                      : 'Resume target: ${widget.career}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    _Field(
                      controller: _nameController,
                      label: 'Full name',
                      icon: Icons.person_rounded,
                      validator: _required,
                    ),
                    _Field(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: _required,
                    ),
                    _Field(
                      controller: _phoneController,
                      label: 'Phone',
                      icon: Icons.phone_rounded,
                      keyboardType: TextInputType.phone,
                      validator: _required,
                    ),
                    _Field(
                      controller: _collegeController,
                      label: 'College / University',
                      icon: Icons.account_balance_rounded,
                      validator: _required,
                    ),
                    _Field(
                      controller: _yearController,
                      label: 'Passing year',
                      icon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      validator: _required,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    _Field(
                      controller: _careerController,
                      label: 'Career target',
                      icon: Icons.work_rounded,
                      validator: _required,
                    ),
                    _Field(
                      controller: _degreeController,
                      label: 'Degree / Course',
                      icon: Icons.school_rounded,
                      validator: _required,
                    ),
                    _Field(
                      controller: _streamController,
                      label: 'Stream',
                      icon: Icons.account_tree_rounded,
                      validator: _required,
                    ),
                    _Field(
                      controller: _marksController,
                      label: 'Marks',
                      icon: Icons.bar_chart_rounded,
                      keyboardType: TextInputType.number,
                      validator: _marksValidator,
                    ),
                    _Field(
                      controller: _skillsController,
                      label: 'Skills separated by commas',
                      icon: Icons.psychology_rounded,
                      validator: _required,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skillPreview
                      .map((skill) => Chip(label: Text(skill)))
                      .toList(),
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _buildResume,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.description_rounded),
                label: Text(_isLoading ? 'Generating...' : 'Generate resume'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?) validator;
  final ValueChanged<String>? onChanged;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }
}
