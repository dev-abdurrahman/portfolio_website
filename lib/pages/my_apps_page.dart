import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';

class MyAppsPage extends StatefulWidget {
  const MyAppsPage({super.key});

  @override
  State<MyAppsPage> createState() => _MyAppsPageState();
}

class _MyAppsPageState extends State<MyAppsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _categories = [
    'For you',
    'Top charts',
    'Downloadable',
    'All apps',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ProjectModel> _filterApps(List<ProjectModel> source) {
    if (_searchQuery.trim().isEmpty) return source;
    final q = _searchQuery.toLowerCase();
    return source.where((app) {
      return app.title.toLowerCase().contains(q) ||
          app.description.toLowerCase().contains(q) ||
          app.tag.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allApps =
        projects.where((p) => p.type == ProjectType.app).toList();
    final filteredApps = _filterApps(allApps);
    final downloadableApps =
        filteredApps.where((p) => p.hasApk).toList();
    final topCharts = List<ProjectModel>.from(filteredApps)
      ..sort((a, b) {
        if (a.hasApk != b.hasApk) return a.hasApk ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });

    final bool isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      appBar: AppBar(
        backgroundColor: AppTheme.bgColor,
        elevation: 0,
        toolbarHeight: 80,
        title: Container(
          height: 45,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.cardBgSecondary,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white10),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search apps by name or category...',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Colors.white38),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close,
                          color: Colors.white54, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        backgroundColor: AppTheme.primaryAccent,
                        radius: 12,
                        child: Text(
                          'AR',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.primaryAccent,
          indicatorWeight: 3,
          labelColor: AppTheme.primaryAccent,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: _categories.map((cat) => Tab(text: cat)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildForYouSection(filteredApps, downloadableApps, isMobile),
          _buildAppListTab(
              'Top Rated & Available', topCharts, isMobile),
          _buildAppListTab(
              'Ready to Download (APK)', downloadableApps, isMobile),
          _buildAppListTab('All Portfolio Apps', filteredApps, isMobile),
        ],
      ),
      bottomNavigationBar: isMobile ? _buildBottomNavBar() : null,
    );
  }

  Widget _buildAppListTab(
      String heading, List<ProjectModel> apps, bool isMobile) {
    if (apps.isEmpty) {
      return const Center(
        child: Text(
          'No matching apps found.',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
        ),
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : 100, vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(heading),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 88,
            ),
            itemCount: apps.length,
            itemBuilder: (context, index) => _buildSmallAppTile(apps[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildForYouSection(List<ProjectModel> apps,
      List<ProjectModel> downloadableApps, bool isMobile) {
    if (apps.isEmpty) {
      return const Center(
        child: Text(
          'No matching apps found.',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
        ),
      );
    }

    return SingleChildScrollView(
      padding:
          EdgeInsets.symmetric(horizontal: isMobile ? 20 : 100, vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
              downloadableApps.isNotEmpty ? 'Ready to Install (APK)' : 'Suggested for you'),
          const SizedBox(height: 20),
          SizedBox(
            height: 225,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: (downloadableApps.isNotEmpty ? downloadableApps : apps)
                  .length,
              itemBuilder: (context, index) {
                final list =
                    downloadableApps.isNotEmpty ? downloadableApps : apps;
                return _buildLargeAppCard(list[index]);
              },
            ),
          ),
          const SizedBox(height: 40),
          _sectionHeader('All Apps'),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 88,
            ),
            itemCount: apps.length,
            itemBuilder: (context, index) => _buildSmallAppTile(apps[index]),
          ),
          const SizedBox(height: 40),
          _sectionHeader('Featured Developer: Abdur Rahman'),
          const SizedBox(height: 20),
          _buildFeaturedBanner(),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Icon(Icons.arrow_forward, color: Colors.white60, size: 20),
      ],
    );
  }

  Widget _buildLargeAppCard(ProjectModel app) {
    return InkWell(
      onTap: () => _showAppDetails(app),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 155,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                gradient: app.iconPath == null
                    ? LinearGradient(
                        colors: app.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: app.iconPath != null
                    ? Image.asset(app.iconPath!, fit: BoxFit.cover)
                    : const Icon(Icons.shop_two_rounded,
                        color: Colors.white, size: 60),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              app.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              '${app.rating} ★ • ${app.fileSize}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallAppTile(ProjectModel app) {
    return InkWell(
      onTap: () => _showAppDetails(app),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                gradient: app.iconPath == null
                    ? LinearGradient(
                        colors: app.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: app.iconPath != null
                    ? Image.asset(app.iconPath!, fit: BoxFit.cover)
                    : const Icon(Icons.shop_two_rounded,
                        color: Colors.white, size: 30),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    app.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    app.tag.split(',').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  Text(
                    '${app.rating} ★  ${app.fileSize}',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _installButton(app),
          ],
        ),
      ),
    );
  }

  Widget _installButton(ProjectModel app) {
    final bool available = app.hasApk;
    return ElevatedButton(
      onPressed: available
          ? () => _downloadApk(app)
          : () => _showAppDetails(app),
      style: ElevatedButton.styleFrom(
        backgroundColor: available
            ? AppTheme.primaryAccent
            : Colors.white.withOpacity(0.05),
        foregroundColor: available ? Colors.black : Colors.white54,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: available ? AppTheme.primaryAccent : Colors.white10,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        minimumSize: const Size(0, 34),
      ),
      child: Text(
        available ? 'Download' : 'Info',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _downloadApk(ProjectModel app) async {
    if (!app.hasApk) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${app.title} APK ডাউনলোড শুরু হচ্ছে...')),
      );
    }
    await launchAppUrl(
      app.apkUrl!,
      context: context,
      errorMessage: 'APK ডাউনলোড করা যায়নি। আবার চেষ্টা করুন।',
    );
  }

  void _showAppDetails(ProjectModel app) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBgSecondary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    decoration: BoxDecoration(
                      gradient: app.iconPath == null
                          ? LinearGradient(
                              colors: app.gradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: app.iconPath != null
                          ? Image.asset(app.iconPath!, fit: BoxFit.cover)
                          : const Icon(Icons.shop_two_rounded,
                              color: Colors.white, size: 36),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Abdur Rahman',
                          style: TextStyle(
                            color: AppTheme.primaryAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'v${app.version} • ${app.fileSize} • ${app.rating} ★',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                app.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              if (app.features.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Key Features',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                ...app.features.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppTheme.primaryAccent, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            f,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              if (app.hasApk) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _downloadApk(app);
                  },
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    'Download APK (${app.fileSize})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryAccent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Android only • Allow "Install from unknown sources" if prompted',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Text(
                    'APK Download Coming Soon',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white54, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeaturedBanner() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/about-photo.png'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.9), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Flutter Portfolio Apps',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            Text('Handcrafted with love by Abdur Rahman',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.7), fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _bottomNavItem(Icons.home_outlined, 'Home', false,
              () => Navigator.pop(context)),
          _bottomNavItem(Icons.apps, 'Apps', _tabController.index == 0,
              () => setState(() => _tabController.animateTo(0))),
          _bottomNavItem(Icons.star_outline, 'Top', _tabController.index == 1,
              () => setState(() => _tabController.animateTo(1))),
          _bottomNavItem(Icons.download_outlined, 'APK',
              _tabController.index == 2,
              () => setState(() => _tabController.animateTo(2))),
        ],
      ),
    );
  }

  Widget _bottomNavItem(
      IconData icon, String label, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isActive ? AppTheme.primaryAccent : Colors.white60,
                size: 22),
            Text(label,
                style: TextStyle(
                    color: isActive ? AppTheme.primaryAccent : Colors.white60,
                    fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
