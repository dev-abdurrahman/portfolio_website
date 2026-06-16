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
  final String rating;
  final String size;
  final String downloads;
  final List<String>? screenshots;

  ProjectModel({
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
    this.rating = '4.8',
    this.size = '12 MB',
    this.downloads = '10K+',
    this.screenshots,
  });
}

final List<ProjectModel> projects = [
  ProjectModel(
    title: 'তালিমুল কুরআন কায়দা',
    description: 'সহজ পদ্ধতিতে কুরআন শেখার ডিজিটাল কায়দা অ্যাপ। এতে রয়েছে আরবী হরফ পরিচয়, মাখরাজ, তাজবীদ এবং অনুশীলনের জন্য বিভিন্ন সূরা। এটি একটি অফলাইন অ্যাপ যা আপনাকে সঠিক উচ্চারণে কুরআন শিখতে সাহায্য করবে।',
    tag: 'Flutter, Education',
    liveUrl: '#',
    githubUrl: 'https://github.com/dev-abdurrahman',
    apkUrl: 'assets/apk/talimul_quran_qayda.apk',
    iconPath: 'assets/apk/apps logo/talimul_quran_qayda.png',
    gradient: [const Color(0xFF1B5E20), const Color(0xFF4CAF50)],
    type: ProjectType.app,
    isPopular: true,
    rating: '4.9',
    size: '41 MB',
    downloads: '5K+',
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
    liveUrl: 'https://example.com/fittrack',
    githubUrl: 'https://github.com/example/fittrack',
    apkUrl: 'https://github.com/YOUR_USERNAME/REPO_NAME/releases/download/v1.0.0/fittrack.apk',
    gradient: [const Color(0xFF006064), const Color(0xFF0097A7)],
    type: ProjectType.app,
    isPopular: true,
    rating: '4.7',
    size: '15 MB',
    downloads: '1K+',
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
    tag: 'Flutter',
    liveUrl: 'https://example.com/taskly',
    githubUrl: 'https://github.com/example/taskly',
    apkUrl: 'https://github.com/YOUR_USERNAME/REPO_NAME/releases/download/v1.0.0/taskly.apk',
    gradient: [const Color(0xFFE65100), const Color(0xFFFF6F00)],
    type: ProjectType.app,
    isPopular: true,
    rating: '4.6',
    size: '8 MB',
    downloads: '500+',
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
    liveUrl: 'https://example.com/bazaar',
    githubUrl: 'https://github.com/example/bazaar',
    apkUrl: 'https://github.com/YOUR_USERNAME/REPO_NAME/releases/download/v1.0.0/bazaar.apk',
    gradient: [const Color(0xFF880E4F), const Color(0xFF4A148C)],
    type: ProjectType.app,
    isPopular: false,
    rating: '4.5',
    size: '22 MB',
    downloads: '2K+',
  ),
];
