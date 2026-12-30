import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import 'project_card.dart';

class PortfolioSection extends StatefulWidget {
  final VoidCallback? onOpenMyApps;

  const PortfolioSection({super.key, this.onOpenMyApps});

  @override
  State<PortfolioSection> createState() => _PortfolioSectionState();
}

class _PortfolioSectionState extends State<PortfolioSection> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 900;

    final List<ProjectModel> filteredProjects = projects.where((p) {
      if (p.type == ProjectType.app && !p.isPopular) return false;
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Websites') return p.type == ProjectType.website;
      if (_selectedFilter == 'Apps') return p.type == ProjectType.app;
      return true;
    }).toList();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 100,
        vertical: isMobile ? 60 : 100,
      ),
      child: Column(
        children: [
          const Text(
            'FEATURED WORK',
            style: TextStyle(
              color: AppTheme.primaryAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 15),
          Text('My Portfolio',
              style:
                  AppTheme.headingStyle.copyWith(fontSize: isMobile ? 32 : 48)),
          const SizedBox(height: 45),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: ['All', 'Websites', 'Apps']
                .map((filter) => _filterTab(filter, isMobile))
                .toList(),
          ),
          const SizedBox(height: 50),
          if (isMobile)
            Column(
              children: filteredProjects.asMap().entries.map((entry) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: entry.key < filteredProjects.length - 1 ? 24 : 0,
                  ),
                  child: ProjectCard(project: entry.value),
                );
              }).toList(),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const double spacing = 30;
                final double cardWidth = (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: filteredProjects.map((project) {
                    return SizedBox(
                      width: cardWidth,
                      child: ProjectCard(project: project),
                    );
                  }).toList(),
                );
              },
            ),
          if (widget.onOpenMyApps != null) ...[
            const SizedBox(height: 45),
            OutlinedButton.icon(
              onPressed: widget.onOpenMyApps,
              icon: const Icon(Icons.shop_two_outlined,
                  color: AppTheme.primaryAccent),
              label: const Text(
                'Browse All Apps & Download APKs',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: AppTheme.primaryAccent.withOpacity(0.6), width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterTab(String label, bool isMobile) {
    final bool isActive = _selectedFilter == label;
    return _HoverableTab(
      label: label,
      isActive: isActive,
      isMobile: isMobile,
      onTap: () => setState(() => _selectedFilter = label),
    );
  }
}

class _HoverableTab extends StatefulWidget {
  final String label;
  final bool isActive;
  final bool isMobile;
  final VoidCallback onTap;

  const _HoverableTab({
    required this.label,
    required this.isActive,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<_HoverableTab> createState() => _HoverableTabState();
}

class _HoverableTabState extends State<_HoverableTab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 20 : 30, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isActive
                    ? AppTheme.primaryAccent
                    : (_isHovered
                        ? AppTheme.primaryAccent.withOpacity(0.5)
                        : Colors.transparent),
                width: 2,
              ),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isActive
                  ? AppTheme.primaryAccent
                  : (_isHovered ? Colors.white : Colors.white60),
              fontWeight: widget.isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
