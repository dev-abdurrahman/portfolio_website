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
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 900;
    final int columns = width >= 1180 ? 3 : (width >= 900 ? 2 : 1);

    final List<ProjectModel> filteredProjects = projects.where((p) {
      if (p.type == ProjectType.app && !p.isPopular) return false;
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Websites') return p.type == ProjectType.website;
      if (_selectedFilter == 'Apps') return p.type == ProjectType.app;
      return true;
    }).toList();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 80,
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
          Text(
            'My Portfolio',
            style: AppTheme.headingStyle.copyWith(fontSize: isMobile ? 32 : 48),
          ),
          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFF14151A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: ['All', 'Websites', 'Apps']
                  .map((filter) => _filterTab(filter, isMobile))
                  .toList(),
            ),
          ),
          const SizedBox(height: 48),
          if (columns == 1)
            Column(
              children: filteredProjects.asMap().entries.map((entry) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: entry.key < filteredProjects.length - 1 ? 22 : 0,
                  ),
                  child: ProjectCard(
                    project: entry.value,
                    stretchFooter: false,
                  ),
                );
              }).toList(),
            )
          else
            _buildGridRows(filteredProjects, columns),
          if (widget.onOpenMyApps != null) ...[
            const SizedBox(height: 48),
            OutlinedButton.icon(
              onPressed: widget.onOpenMyApps,
              icon: const Icon(Icons.shop_two_outlined,
                  color: AppTheme.primaryAccent),
              label: const Text(
                'Browse All Apps & Download APKs',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AppTheme.primaryAccent.withOpacity(0.55),
                  width: 1.5,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGridRows(List<ProjectModel> items, int columns) {
    final List<Widget> rows = [];
    for (int i = 0; i < items.length; i += columns) {
      final List<Widget> rowChildren = [];
      for (int c = 0; c < columns; c++) {
        if (c > 0) rowChildren.add(const SizedBox(width: 24));
        if (i + c < items.length) {
          rowChildren.add(
            Expanded(
              child: ProjectCard(
                project: items[i + c],
                stretchFooter: true,
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: i + columns < items.length ? 24 : 0,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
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
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.symmetric(
            horizontal: widget.isMobile ? 18 : 26,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppTheme.primaryAccent
                : (_isHovered
                    ? Colors.white.withOpacity(0.05)
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isActive
                  ? Colors.black
                  : (_isHovered ? Colors.white : Colors.white60),
              fontWeight: widget.isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 14.5,
            ),
          ),
        ),
      ),
    );
  }
}
