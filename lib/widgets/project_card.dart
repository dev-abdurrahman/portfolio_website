import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;

  const ProjectCard({super.key, required this.project});

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        transform: _isHovered
            ? (Matrix4.identity()..translate(0.0, -8.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              project.gradient[0].withOpacity(0.9),
              project.gradient[1].withOpacity(0.75),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: _isHovered
                ? AppTheme.primaryAccent.withOpacity(0.55)
                : Colors.white.withOpacity(0.1),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (_isHovered ? project.gradient[0] : Colors.black)
                  .withOpacity(0.4),
              blurRadius: _isHovered ? 36 : 15,
              offset: Offset(0, _isHovered ? 14 : 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.02),
                ),
              ),
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(
                  project.type == ProjectType.app
                      ? Icons.phone_android
                      : Icons.web,
                  size: 140,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(26.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              project.tag,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.primaryAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        if (project.iconPath != null) ...[
                          const SizedBox(width: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              project.iconPath!,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            project.title,
                            style: AppTheme.headingStyle
                                .copyWith(fontSize: 24, letterSpacing: -0.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_isHovered)
                          const Icon(Icons.arrow_forward_rounded,
                                  color: AppTheme.primaryAccent)
                              .animate()
                              .moveX(begin: -8, end: 0)
                              .fadeIn(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      project.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 14.5,
                        height: 1.5,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 20,
                      runSpacing: 10,
                      children: [
                        if (project.hasLiveUrl)
                          _actionButton(
                            Icons.launch,
                            'Live Demo',
                            () => launchAppUrl(project.liveUrl, context: context),
                          ),
                        if (project.hasGithubUrl)
                          _actionButton(
                            Icons.code,
                            'GitHub',
                            () => launchAppUrl(project.githubUrl,
                                context: context),
                          ),
                      ],
                    ),
                    if (project.hasApk) ...[
                      const SizedBox(height: 16),
                      _apkButton(context, project),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 500.ms),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppTheme.primaryAccent),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apkButton(BuildContext context, ProjectModel project) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('${project.title} APK ডাউনলোড হচ্ছে...')),
              );
            }
            await launchAppUrl(
              project.apkUrl!,
              context: context,
              errorMessage: 'APK ডাউনলোড করা যায়নি।',
            );
          },
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(
            'DOWNLOAD APK (${project.fileSize})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryAccent,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 44),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: _isHovered ? 8 : 0,
            shadowColor: AppTheme.primaryAccent.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'v${project.version} • Android only • Enable Unknown Sources',
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }
}
