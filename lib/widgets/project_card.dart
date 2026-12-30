import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final bool stretchFooter;

  const ProjectCard({
    super.key,
    required this.project,
    this.stretchFooter = false,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final tags = project.tag
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        transform: _isHovered
            ? (Matrix4.identity()..translate(0.0, -6.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                const Color(0xFF14151A),
                project.gradient[0],
                _isHovered ? 0.22 : 0.14,
              )!,
              const Color(0xFF111216),
            ],
          ),
          border: Border.all(
            color: _isHovered
                ? AppTheme.primaryAccent.withOpacity(0.5)
                : Colors.white.withOpacity(0.08),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? project.gradient[0].withOpacity(0.28)
                  : Colors.black.withOpacity(0.35),
              blurRadius: _isHovered ? 32 : 18,
              offset: Offset(0, _isHovered ? 14 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Column(
            mainAxisSize:
                widget.stretchFooter ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subtle top accent bar matching project palette
              Container(
                height: 3.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: project.gradient),
                ),
              ),
              if (widget.stretchFooter)
                Expanded(child: _buildBody(context, project, tags))
              else
                _buildBody(context, project, tags),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 450.ms),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProjectModel project,
    List<String> tags,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize:
            widget.stretchFooter ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildProjectIcon(project),
              const SizedBox(width: 12),
              _buildStatusPill(project),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            project.title,
            style: AppTheme.headingStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: tags.map(_buildTagChip).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            project.description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.72),
              fontSize: 13.8,
              height: 1.55,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.stretchFooter)
            const Spacer()
          else
            const SizedBox(height: 20),
          const SizedBox(height: 18),
          Divider(color: Colors.white.withOpacity(0.08), height: 1),
          const SizedBox(height: 16),
          _buildActionRow(context, project),
        ],
      ),
    );
  }

  Widget _buildProjectIcon(ProjectModel project) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: project.iconPath == null
            ? LinearGradient(
                colors: project.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        border: Border.all(color: Colors.white.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(
            color: project.gradient[0].withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: project.iconPath != null
            ? Image.asset(project.iconPath!, fit: BoxFit.cover)
            : Icon(
                project.type == ProjectType.app
                    ? Icons.phone_android_rounded
                    : Icons.public_rounded,
                color: Colors.white,
                size: 26,
              ),
      ),
    );
  }

  Widget _buildStatusPill(ProjectModel project) {
    final bool hasApk = project.hasApk;
    final String label = hasApk
        ? 'APK • ${project.fileSize}'
        : (project.type == ProjectType.app ? 'MOBILE APP' : 'WEB PROJECT');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasApk
            ? AppTheme.primaryAccent.withOpacity(0.12)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasApk
              ? AppTheme.primaryAccent.withOpacity(0.35)
              : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasApk) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppTheme.primaryAccent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: hasApk ? AppTheme.primaryAccent : Colors.white60,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Text(
        tag,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, ProjectModel project) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              if (project.hasGithubUrl)
                _textLink(
                  Icons.code_rounded,
                  'GitHub',
                  () => launchAppUrl(project.githubUrl, context: context),
                ),
              if (project.hasLiveUrl)
                _textLink(
                  Icons.open_in_new_rounded,
                  'Live Demo',
                  () => launchAppUrl(project.liveUrl, context: context),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (project.hasApk)
          ElevatedButton.icon(
            onPressed: () async {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${project.title} APK ডাউনলোড হচ্ছে...'),
                  ),
                );
              }
              await launchAppUrl(
                project.apkUrl!,
                context: context,
                errorMessage: 'APK ডাউনলোড করা যায়নি।',
              );
            },
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text(
              'Get APK',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: _isHovered ? 6 : 0,
              shadowColor: AppTheme.primaryAccent.withOpacity(0.45),
            ),
          )
        else if (project.hasLiveUrl)
          OutlinedButton.icon(
            onPressed: () => launchAppUrl(project.liveUrl, context: context),
            icon: const Icon(Icons.arrow_outward_rounded, size: 15),
            label: const Text(
              'Preview',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withOpacity(0.18)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: const Text(
              'Coming Soon',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _textLink(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryAccent),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
