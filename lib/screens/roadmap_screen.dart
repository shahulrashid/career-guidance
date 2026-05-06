import 'package:flutter/material.dart';

import '../app_theme.dart';

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  late CareerRoadmap _selected = _roadmaps.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career roadmap'),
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
                  const Icon(Icons.map_rounded, color: Colors.white, size: 30),
                  const SizedBox(height: 12),
                  const Text(
                    'Career Roadmap Generator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick a career and follow a focused learning path with skills, projects, and interview targets.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.84),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose career',
                    style: TextStyle(
                      color: AppTheme.text(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _roadmaps.map((roadmap) {
                      final selected = roadmap.title == _selected.title;
                      return ChoiceChip(
                        label: Text(roadmap.title),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _selected = roadmap;
                        }),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _RoadmapHeader(roadmap: _selected),
            const SizedBox(height: 16),
            _SkillSection(title: 'Core skills', items: _selected.skills),
            const SizedBox(height: 16),
            _TimelineSection(steps: _selected.steps),
            const SizedBox(height: 16),
            _SkillSection(title: 'Portfolio projects', items: _selected.projects),
            const SizedBox(height: 16),
            _SkillSection(title: 'Interview focus', items: _selected.interviewFocus),
          ],
        ),
      ),
    );
  }
}

class _RoadmapHeader extends StatelessWidget {
  final CareerRoadmap roadmap;

  const _RoadmapHeader({required this.roadmap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: roadmap.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(roadmap.icon, color: roadmap.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roadmap.title,
                      style: TextStyle(
                        color: AppTheme.text(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      roadmap.duration,
                      style: TextStyle(
                        color: roadmap.color,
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
          Text(
            roadmap.summary,
            style: TextStyle(
              color: AppTheme.muted(context),
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineSection extends StatelessWidget {
  final List<RoadmapStep> steps;

  const _TimelineSection({required this.steps});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Learning path',
            style: TextStyle(
              color: AppTheme.text(context),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key + 1;
            final step = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: index == steps.length ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$index',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: TextStyle(
                            color: AppTheme.text(context),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.detail,
                          style: TextStyle(
                            color: AppTheme.muted(context),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SkillSection extends StatelessWidget {
  final String title;
  final List<String> items;

  const _SkillSection({required this.title, required this.items});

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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) => Chip(label: Text(item))).toList(),
          ),
        ],
      ),
    );
  }
}

class CareerRoadmap {
  final String title;
  final String duration;
  final String summary;
  final IconData icon;
  final Color color;
  final List<String> skills;
  final List<RoadmapStep> steps;
  final List<String> projects;
  final List<String> interviewFocus;

  const CareerRoadmap({
    required this.title,
    required this.duration,
    required this.summary,
    required this.icon,
    required this.color,
    required this.skills,
    required this.steps,
    required this.projects,
    required this.interviewFocus,
  });
}

class RoadmapStep {
  final String title;
  final String detail;

  const RoadmapStep(this.title, this.detail);
}

const List<CareerRoadmap> _roadmaps = [
  CareerRoadmap(
    title: 'Data Scientist',
    duration: '6 to 9 months',
    summary: 'Build prediction systems from raw data using statistics, Python, machine learning, and clear business storytelling.',
    icon: Icons.insights_rounded,
    color: Color(0xFF2563EB),
    skills: ['Python', 'Statistics', 'SQL', 'Pandas', 'Scikit-learn', 'Visualization', 'Model evaluation'],
    steps: [
      RoadmapStep('Python and data basics', 'Learn Python, NumPy, Pandas, data cleaning, joins, missing values, and exploratory analysis.'),
      RoadmapStep('Statistics foundation', 'Study probability, distributions, hypothesis testing, regression, correlation, and sampling.'),
      RoadmapStep('Machine learning', 'Practice classification, regression, clustering, feature engineering, cross validation, and metrics.'),
      RoadmapStep('Deployment basics', 'Package a model with Flask or FastAPI and explain model decisions with charts and reports.'),
    ],
    projects: ['Student performance predictor', 'Customer churn model', 'Sales forecasting dashboard'],
    interviewFocus: ['SQL queries', 'ML metrics', 'Feature engineering', 'Statistics questions', 'Project explanation'],
  ),
  CareerRoadmap(
    title: 'AI/ML Engineer',
    duration: '8 to 12 months',
    summary: 'Focus on building, training, tuning, and deploying ML and deep learning models for production use.',
    icon: Icons.psychology_rounded,
    color: Color(0xFF7C3AED),
    skills: ['Python', 'TensorFlow', 'PyTorch', 'Deep Learning', 'NLP', 'MLOps', 'Docker'],
    steps: [
      RoadmapStep('ML fundamentals', 'Master supervised learning, unsupervised learning, loss functions, optimization, and validation.'),
      RoadmapStep('Deep learning', 'Learn neural networks, CNNs, RNNs, transformers, embeddings, and transfer learning.'),
      RoadmapStep('MLOps workflow', 'Track experiments, version datasets, containerize inference APIs, and monitor model performance.'),
      RoadmapStep('Specialize', 'Choose NLP, computer vision, recommender systems, or generative AI and build deeper projects.'),
    ],
    projects: ['Image classifier API', 'Resume ranking NLP model', 'Recommendation engine'],
    interviewFocus: ['Neural networks', 'Overfitting', 'Model deployment', 'Python coding', 'System design for ML'],
  ),
  CareerRoadmap(
    title: 'Software Engineer',
    duration: '5 to 8 months',
    summary: 'Prepare for product engineering roles by mastering programming, DSA, clean code, testing, and system design basics.',
    icon: Icons.code_rounded,
    color: Color(0xFF0F766E),
    skills: ['Java or Python', 'DSA', 'OOP', 'Git', 'Testing', 'System Design', 'Databases'],
    steps: [
      RoadmapStep('Programming depth', 'Learn one main language well, including OOP, collections, files, exceptions, and debugging.'),
      RoadmapStep('DSA practice', 'Study arrays, strings, linked lists, stacks, queues, trees, graphs, recursion, and dynamic programming.'),
      RoadmapStep('Engineering habits', 'Use Git, write unit tests, read logs, refactor code, and follow clean code principles.'),
      RoadmapStep('System basics', 'Understand APIs, databases, caching, queues, authentication, and simple service architecture.'),
    ],
    projects: ['Task manager app', 'Library management system', 'REST API with authentication'],
    interviewFocus: ['DSA problems', 'OOP design', 'Database basics', 'Debugging', 'Project architecture'],
  ),
  CareerRoadmap(
    title: 'Web Developer',
    duration: '4 to 7 months',
    summary: 'Create responsive websites and full-stack web apps using frontend, backend, API, and deployment skills.',
    icon: Icons.web_rounded,
    color: Color(0xFFEA580C),
    skills: ['HTML', 'CSS', 'JavaScript', 'React', 'Node.js', 'REST APIs', 'Responsive UI'],
    steps: [
      RoadmapStep('Frontend basics', 'Learn semantic HTML, CSS layout, responsive design, accessibility, and JavaScript fundamentals.'),
      RoadmapStep('Frontend framework', 'Build React components, manage state, handle forms, routing, and API calls.'),
      RoadmapStep('Backend basics', 'Create Node or Python APIs, connect databases, validate input, and handle authentication.'),
      RoadmapStep('Deploy and polish', 'Deploy apps, improve loading states, handle errors, and make projects mobile friendly.'),
    ],
    projects: ['Portfolio website', 'E-commerce product page', 'Full-stack blog app'],
    interviewFocus: ['JavaScript', 'React state', 'CSS layout', 'API integration', 'Browser debugging'],
  ),
  CareerRoadmap(
    title: 'Backend Developer',
    duration: '5 to 8 months',
    summary: 'Build reliable APIs, databases, services, authentication flows, and scalable server-side systems.',
    icon: Icons.dns_rounded,
    color: Color(0xFF0891B2),
    skills: ['Python/Java/Node.js', 'REST APIs', 'SQL', 'NoSQL', 'Authentication', 'Docker', 'Microservices'],
    steps: [
      RoadmapStep('Language and API basics', 'Pick Python, Java, or Node.js and build CRUD APIs with validation and error handling.'),
      RoadmapStep('Database design', 'Learn schema design, indexing, joins, transactions, migrations, and query optimization.'),
      RoadmapStep('Production patterns', 'Add authentication, caching, logging, background jobs, rate limits, and testing.'),
      RoadmapStep('Scale concepts', 'Study load balancing, queues, microservices, Docker, and basic cloud deployment.'),
    ],
    projects: ['Authentication API', 'Job portal backend', 'Payment-ready order service'],
    interviewFocus: ['API design', 'SQL', 'Auth flow', 'Caching', 'Backend system design'],
  ),
  CareerRoadmap(
    title: 'Mobile App Developer',
    duration: '5 to 8 months',
    summary: 'Build Android, iOS, or cross-platform apps with polished UI, APIs, local storage, and release-ready workflows.',
    icon: Icons.phone_android_rounded,
    color: Color(0xFFDB2777),
    skills: ['Flutter', 'Dart', 'Kotlin', 'Swift', 'Firebase', 'REST APIs', 'App state'],
    steps: [
      RoadmapStep('App fundamentals', 'Learn layouts, navigation, state, forms, lists, themes, and platform-specific behavior.'),
      RoadmapStep('Data integration', 'Connect REST APIs, parse JSON, manage loading states, and store data locally.'),
      RoadmapStep('Production features', 'Add authentication, push notifications, analytics, crash handling, and permissions.'),
      RoadmapStep('Release process', 'Prepare icons, builds, signing, store assets, and performance checks.'),
    ],
    projects: ['Expense tracker app', 'Career guidance app', 'Chat app with Firebase'],
    interviewFocus: ['State management', 'API calls', 'Navigation', 'Local storage', 'App lifecycle'],
  ),
  CareerRoadmap(
    title: 'Cloud Engineer',
    duration: '6 to 9 months',
    summary: 'Run applications on cloud platforms with Linux, networking, containers, automation, and monitoring.',
    icon: Icons.cloud_rounded,
    color: Color(0xFF0284C7),
    skills: ['Linux', 'AWS/Azure/GCP', 'Docker', 'Kubernetes', 'Terraform', 'CI/CD', 'Monitoring'],
    steps: [
      RoadmapStep('Linux and networking', 'Learn shell commands, processes, permissions, DNS, HTTP, ports, firewalls, and SSH.'),
      RoadmapStep('Cloud services', 'Study compute, storage, databases, IAM, VPC, load balancers, and serverless basics.'),
      RoadmapStep('Containers and IaC', 'Use Docker, Kubernetes, Terraform, and CI/CD pipelines to deploy repeatable systems.'),
      RoadmapStep('Operations', 'Set up logs, metrics, alerts, backups, cost checks, and incident response habits.'),
    ],
    projects: ['Dockerized web app deployment', 'Terraform cloud infrastructure', 'CI/CD pipeline with monitoring'],
    interviewFocus: ['Linux commands', 'Cloud architecture', 'Docker', 'Kubernetes', 'Networking basics'],
  ),
  CareerRoadmap(
    title: 'Cybersecurity Analyst',
    duration: '6 to 10 months',
    summary: 'Protect systems by learning networking, security monitoring, vulnerability assessment, and incident response.',
    icon: Icons.security_rounded,
    color: Color(0xFFDC2626),
    skills: ['Networking', 'Linux', 'OWASP', 'SIEM', 'Pen Testing', 'Incident Response', 'Risk'],
    steps: [
      RoadmapStep('Security foundation', 'Learn TCP/IP, Linux, Windows basics, web security, encryption, and common attack types.'),
      RoadmapStep('Defensive tools', 'Practice SIEM, log analysis, IDS, vulnerability scanning, and alert investigation.'),
      RoadmapStep('Web and network testing', 'Study OWASP Top 10, Nmap, Burp Suite, Kali, and responsible penetration testing.'),
      RoadmapStep('Incident response', 'Document findings, triage incidents, write reports, and recommend controls.'),
    ],
    projects: ['Home lab SIEM dashboard', 'OWASP vulnerability report', 'Network scan and hardening report'],
    interviewFocus: ['Networking', 'OWASP', 'Log analysis', 'Security tools', 'Incident scenarios'],
  ),
  CareerRoadmap(
    title: 'Data Analyst',
    duration: '3 to 6 months',
    summary: 'Turn business data into clear insights using spreadsheets, SQL, dashboards, and practical statistics.',
    icon: Icons.bar_chart_rounded,
    color: Color(0xFF16A34A),
    skills: ['Excel', 'SQL', 'Power BI', 'Tableau', 'Python', 'Statistics', 'Storytelling'],
    steps: [
      RoadmapStep('Spreadsheet analysis', 'Master formulas, pivot tables, cleaning, charts, lookup functions, and reporting.'),
      RoadmapStep('SQL', 'Practice filtering, joins, grouping, window functions, CTEs, and business case queries.'),
      RoadmapStep('Dashboards', 'Build Power BI or Tableau dashboards with KPIs, filters, and readable visuals.'),
      RoadmapStep('Business storytelling', 'Explain insights, assumptions, recommendations, and next actions clearly.'),
    ],
    projects: ['Sales KPI dashboard', 'Student placement analysis', 'Customer segmentation report'],
    interviewFocus: ['SQL joins', 'Excel formulas', 'Dashboard design', 'Business metrics', 'Case studies'],
  ),
  CareerRoadmap(
    title: 'Database Administrator',
    duration: '5 to 8 months',
    summary: 'Manage databases with strong SQL, backup, recovery, performance tuning, security, and reliability skills.',
    icon: Icons.storage_rounded,
    color: Color(0xFF4F46E5),
    skills: ['SQL', 'MySQL/PostgreSQL/Oracle', 'Backup', 'Recovery', 'Indexing', 'Tuning', 'Security'],
    steps: [
      RoadmapStep('SQL and schema design', 'Learn tables, relationships, constraints, normalization, views, and stored procedures.'),
      RoadmapStep('Administration', 'Practice users, roles, permissions, backups, restoration, replication, and scheduled jobs.'),
      RoadmapStep('Performance tuning', 'Use indexes, query plans, partitioning, caching, and slow query analysis.'),
      RoadmapStep('Reliability', 'Plan monitoring, disaster recovery, migrations, audit logs, and access control.'),
    ],
    projects: ['College database system', 'Backup and restore automation', 'Query tuning case study'],
    interviewFocus: ['SQL queries', 'Indexes', 'Backup strategy', 'Normalization', 'Transactions'],
  ),
  CareerRoadmap(
    title: 'UI/UX Designer',
    duration: '4 to 7 months',
    summary: 'Design useful digital products through research, wireframes, prototypes, visual systems, and usability testing.',
    icon: Icons.design_services_rounded,
    color: Color(0xFF9333EA),
    skills: ['Figma', 'User Research', 'Wireframes', 'Prototyping', 'Design Systems', 'Accessibility', 'Usability Testing'],
    steps: [
      RoadmapStep('Design fundamentals', 'Learn layout, typography, spacing, color, hierarchy, accessibility, and interaction patterns.'),
      RoadmapStep('Research and flows', 'Create personas, user journeys, information architecture, and task flows.'),
      RoadmapStep('Figma workflow', 'Build wireframes, components, variants, prototypes, and responsive screens.'),
      RoadmapStep('Portfolio case studies', 'Document problem, research, design choices, testing, and final improvements.'),
    ],
    projects: ['Mobile app redesign', 'Dashboard UX case study', 'Design system starter kit'],
    interviewFocus: ['Design process', 'Figma', 'Accessibility', 'Case study storytelling', 'Usability decisions'],
  ),
  CareerRoadmap(
    title: 'Embedded Systems Engineer',
    duration: '7 to 12 months',
    summary: 'Build software for hardware using C/C++, microcontrollers, sensors, protocols, and real-time thinking.',
    icon: Icons.memory_rounded,
    color: Color(0xFFCA8A04),
    skills: ['C/C++', 'Microcontrollers', 'Embedded C', 'RTOS', 'IoT', 'UART/SPI/I2C', 'PCB basics'],
    steps: [
      RoadmapStep('C and electronics basics', 'Learn C, pointers, memory, digital electronics, sensors, ADC, timers, and interrupts.'),
      RoadmapStep('Microcontrollers', 'Practice Arduino, STM32, ESP32, GPIO, UART, SPI, I2C, PWM, and debugging.'),
      RoadmapStep('Real-time systems', 'Study RTOS tasks, scheduling, queues, memory limits, and power optimization.'),
      RoadmapStep('IoT integration', 'Connect devices to cloud, send sensor data, handle firmware updates, and document circuits.'),
    ],
    projects: ['Smart weather station', 'Line follower robot', 'IoT energy monitor'],
    interviewFocus: ['C pointers', 'Interrupts', 'Protocols', 'RTOS basics', 'Hardware debugging'],
  ),
  CareerRoadmap(
    title: 'Network Engineer',
    duration: '5 to 8 months',
    summary: 'Design, configure, troubleshoot, and secure computer networks using routing, switching, Linux, and firewalls.',
    icon: Icons.router_rounded,
    color: Color(0xFF0D9488),
    skills: ['Networking', 'CCNA', 'Routing', 'Switching', 'Linux', 'Firewall', 'VPN'],
    steps: [
      RoadmapStep('Network fundamentals', 'Learn OSI model, TCP/IP, subnetting, VLANs, DNS, DHCP, NAT, and wireless basics.'),
      RoadmapStep('Routing and switching', 'Practice static routing, OSPF, STP, trunking, ACLs, and device configuration.'),
      RoadmapStep('Security and services', 'Configure firewalls, VPNs, monitoring, Linux network commands, and access policies.'),
      RoadmapStep('Troubleshooting', 'Use ping, traceroute, Wireshark, logs, packet captures, and structured diagnosis.'),
    ],
    projects: ['Packet Tracer campus network', 'Firewall rule lab', 'Network troubleshooting report'],
    interviewFocus: ['Subnetting', 'Routing', 'Switching', 'DNS/DHCP', 'Troubleshooting scenarios'],
  ),
];
