import 'package:flutter/material.dart';

enum ProjectType { website, app }

class ProjectModel {
  final String title;
  final String description;
  final String tag;
  final String liveUrl;
  final String githubUrl;
  final String? apkUrl;
  final String? iconPath;
  final List<Color> gradient;
  final ProjectType type;
  final bool isPopular;
  final String version;
  final String fileSize;
  final String rating;
  final List<String> features;

  const ProjectModel({
    required this.title,
    required this.description,
    required this.tag,
    required this.liveUrl,
    required this.githubUrl,
    this.apkUrl,
    this.iconPath,
    required this.gradient,
    required this.type,
    this.isPopular = false,
    this.version = '1.0.0',
    this.fileSize = '12 MB',
    this.rating = '4.8',
    this.features = const [],
  });

  bool get hasLiveUrl => liveUrl.trim().isNotEmpty && liveUrl.trim() != '#';
  bool get hasGithubUrl =>
      githubUrl.trim().isNotEmpty && !githubUrl.contains('example.com');
  bool get hasApk => apkUrl != null && apkUrl!.trim().isNotEmpty;
}

final List<ProjectModel> projects = [
  ProjectModel(
    title: 'AI Money Manager',
    description:
        'Smart offline personal finance & expense tracker with free AI intelligence, voice/text input, PDF reports, smart Q&A, insights, and anomaly detection.',
    tag: 'Flutter, AI, Finance',
    liveUrl: '',
    githubUrl: 'https://github.com/dev-abdurrahman',
    apkUrl: 'downloads/AI_Money_Manager_v1.0.0.apk',
    iconPath: 'assets/apk/apps logo/ai_money_manager.png',
    gradient: [const Color(0xFF001B6B), const Color(0xFF0047AB)],
    type: ProjectType.app,
    isPopular: true,
    version: '1.0.0',
    fileSize: '36.5 MB',
    rating: '4.9',
    features: [
      'Free Offline AI Intelligence & Smart Q&A',
      'Fast Text & Voice Expense Entry',
      'Visual Spending Insights & Anomaly Detection',
      'PDF Report Export & Biometric Lock',
    ],
  ),
  ProjectModel(
    title: 'তালিমুল কুরআন কায়দা',
    description: 'সহজ পদ্ধতিতে কুরআন শেখার ডিজিটাল কায়দা অ্যাপ।',
    tag: 'Flutter, Education',
    liveUrl: '',
    githubUrl: 'https://github.com/dev-abdurrahman',
    apkUrl: 'assets/assets/apk/talimul_quran_qayda.apk',
    iconPath: 'assets/apk/apps logo/talimul_quran_qayda.png',
    gradient: [const Color(0xFF1B5E20), const Color(0xFF4CAF50)],
    type: ProjectType.app,
    isPopular: true,
    version: '1.0.0',
    fileSize: '40.9 MB',
    rating: '4.9',
    features: [
      'সহজ ও পরিচ্ছন্ন কুরআন শিক্ষা ইন্টারফেস',
      'সম্পূর্ণ অফলাইনে ব্যবহারযোগ্য',
      'শিশু ও বড়দের জন্য উপযোগী পাঠক্রম',
    ],
  ),
  ProjectModel(
    title: 'LuxeCart',
    description: 'Full WooCommerce fashion store with custom theme integration.',
    tag: 'WooCommerce',
    liveUrl: 'https://example.com/luxecart',
    githubUrl: 'https://github.com/example/luxecart',
    gradient: [const Color(0xFF4A148C), const Color(0xFF0D47A1)],
    type: ProjectType.website,
  ),
  ProjectModel(
    title: 'FitTrack',
    description: 'Complete workout tracking app with real-time Firebase sync.',
    tag: 'Flutter, Firebase',
    liveUrl: '',
    githubUrl: 'https://github.com/dev-abdurrahman',
    gradient: [const Color(0xFF006064), const Color(0xFF0097A7)],
    type: ProjectType.app,
    isPopular: true,
    version: '1.0.0',
    fileSize: '18.0 MB',
    rating: '4.7',
    features: [
      'Daily Workout & Habit Tracking',
      'Real-time Firebase Cloud Sync',
    ],
  ),
  ProjectModel(
    title: 'EduLearn',
    description: 'LMS portal built with WordPress for online education.',
    tag: 'WordPress, LMS',
    liveUrl: 'https://example.com/edulearn',
    githubUrl: 'https://github.com/example/edulearn',
    gradient: [const Color(0xFF1B5E20), const Color(0xFF004D40)],
    type: ProjectType.website,
  ),
  ProjectModel(
    title: 'Taskly Pro',
    description: 'Task management app with Kanban board and local storage.',
    tag: 'Flutter, Productivity',
    liveUrl: '',
    githubUrl: 'https://github.com/dev-abdurrahman',
    gradient: [const Color(0xFFE65100), const Color(0xFFFF6F00)],
    type: ProjectType.app,
    isPopular: true,
    version: '1.0.0',
    fileSize: '14.5 MB',
    rating: '4.8',
    features: [
      'Kanban Board & Priority Tags',
      'Offline-first Local Persistence',
    ],
  ),
  ProjectModel(
    title: 'EstateFlow',
    description: 'Real estate broker listing site with advanced filtering.',
    tag: 'WordPress',
    liveUrl: 'https://example.com/estateflow',
    githubUrl: 'https://github.com/example/estateflow',
    gradient: [const Color(0xFF004D40), const Color(0xFF00695C)],
    type: ProjectType.website,
  ),
  ProjectModel(
    title: 'Bazaar Express',
    description: 'Online delivery app with live tracking and secure payments.',
    tag: 'Flutter, Firebase',
    liveUrl: '',
    githubUrl: 'https://github.com/dev-abdurrahman',
    gradient: [const Color(0xFF880E4F), const Color(0xFF4A148C)],
    type: ProjectType.app,
    isPopular: false,
    version: '1.0.0',
    fileSize: '22.0 MB',
    rating: '4.7',
    features: [
      'Live Order Tracking',
      'Secure Checkout Flow',
    ],
  ),
];
