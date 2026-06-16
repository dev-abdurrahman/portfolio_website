import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';

class MyAppsPage extends StatefulWidget {
  const MyAppsPage({super.key});

  @override
  State<MyAppsPage> createState() => _MyAppsPageState();
}

class _MyAppsPageState extends State<MyAppsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final List<String> _categories = ['For you', 'Top charts', 'Categories', 'Editors\' Choice'];
  final List<String> _chips = ['Games', 'Apps', 'Offers', 'Books', 'Kids', 'Premium'];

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

  @override
  Widget build(BuildContext context) {
    final allApps = projects.where((p) => p.type == ProjectType.app).toList();
    final filteredApps = allApps.where((app) => 
      app.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      app.description.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
    
    bool isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: AppTheme.bgColor,
              floating: true,
              pinned: true,
              automaticallyImplyLeading: false,
              expandedHeight: 120,
              titleSpacing: 0,
              title: _buildSearchBar(context),
              bottom: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: AppTheme.primaryAccent,
                indicatorWeight: 3,
                labelColor: AppTheme.primaryAccent,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                tabs: _categories.map((cat) => Tab(text: cat)).toList(),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildForYouSection(filteredApps, isMobile),
            _buildTopCharts(filteredApps, isMobile),
            _buildCategories(isMobile),
            _buildEditorsChoice(filteredApps, isMobile),
          ],
        ),
      ),
      bottomNavigationBar: isMobile ? _buildBottomNavBar() : null,
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.cardBgSecondary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2)),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search apps & games',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 15),
                  prefixIcon: const Icon(Icons.search, color: Colors.white38),
                  suffixIcon: _searchQuery.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.close, color: Colors.white38),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : const Icon(Icons.mic_none, color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const CircleAvatar(
            backgroundColor: AppTheme.primaryAccent,
            radius: 16,
            child: Text('A', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildForYouSection(List<ProjectModel> apps, bool isMobile) {
    if (apps.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.white24),
            const SizedBox(height: 16),
            Text('No results for "$_searchQuery"', style: const TextStyle(color: Colors.white70, fontSize: 16)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 100, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _chips.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_chips[index]),
                  selected: index == 1,
                  onSelected: (val) {},
                  backgroundColor: AppTheme.cardBgSecondary,
                  selectedColor: AppTheme.primaryAccent.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: index == 1 ? AppTheme.primaryAccent : Colors.white70,
                    fontWeight: index == 1 ? FontWeight.bold : FontWeight.normal,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: index == 1 ? AppTheme.primaryAccent : Colors.white10)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionHeader('Suggested for you'),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: apps.length,
              itemBuilder: (context, index) => _buildLargeAppCard(apps[index]),
            ),
          ),
          const SizedBox(height: 32),
          _sectionHeader('Recommended for you'),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 80,
            ),
            itemCount: apps.length,
            itemBuilder: (context, index) => _buildSmallAppTile(apps[index]),
          ),
          const SizedBox(height: 32),
          _buildFeaturedBanner(),
        ],
      ),
    );
  }

  Widget _buildTopCharts(List<ProjectModel> apps, bool isMobile) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 100, vertical: 16),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox(width: 30, child: Text('${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold))),
              _buildSmallAppTile(app),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategories(bool isMobile) {
    final categories = ['Action', 'Adventure', 'Arcade', 'Board', 'Card', 'Casino', 'Casual', 'Educational', 'Music', 'Puzzle', 'Racing', 'Role Playing', 'Simulation', 'Strategy', 'Trivia', 'Word'];
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 100, vertical: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.cardBgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Center(child: Text(categories[index], style: const TextStyle(color: Colors.white))),
        );
      },
    );
  }

  Widget _buildEditorsChoice(List<ProjectModel> apps, bool isMobile) {
    if (apps.isEmpty) return const Center(child: Text('No apps available'));
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 100, vertical: 16),
      itemCount: apps.length > 2 ? 2 : apps.length,
      itemBuilder: (context, index) {
        return Card(
          color: AppTheme.cardBgSecondary,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: LinearGradient(colors: apps[index].gradient),
                ),
                child: const Icon(Icons.star, color: Colors.white, size: 50),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: _buildSmallAppTile(apps[index]),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const Icon(Icons.arrow_forward, color: Colors.white60, size: 20),
      ],
    );
  }

  Widget _buildLargeAppCard(ProjectModel app) {
    return InkWell(
      onTap: () => _showAppDetails(app),
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                gradient: app.iconPath == null ? LinearGradient(colors: app.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: app.iconPath != null 
                  ? Image.asset(app.iconPath!, fit: BoxFit.cover)
                  : const Icon(Icons.shop_two_rounded, color: Colors.white, size: 48),
              ),
            ),
            const SizedBox(height: 8),
            Text(app.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w400)),
            Text('${app.size} · ${app.rating} ★', style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallAppTile(ProjectModel app) {
    return InkWell(
      onTap: () => _showAppDetails(app),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              gradient: app.iconPath == null ? LinearGradient(colors: app.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: app.iconPath != null
                ? Image.asset(app.iconPath!, fit: BoxFit.cover)
                : const Icon(Icons.shop_two_rounded, color: Colors.white, size: 24),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(app.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
                const Text('Abdur Rahman', style: TextStyle(color: Colors.white38, fontSize: 12)),
                Text('${app.rating} ★ ${app.size}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          _installButton(app),
        ],
      ),
    );
  }

  Widget _installButton(ProjectModel app) {
    return ElevatedButton(
      onPressed: () => _handleDownload(app),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.05),
        foregroundColor: AppTheme.primaryAccent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Colors.white.withOpacity(0.1))),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        minimumSize: const Size(0, 32),
      ),
      child: const Text('Install', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  void _showAppDetails(ProjectModel app) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.bgColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            gradient: app.iconPath == null ? LinearGradient(colors: app.gradient) : null,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: app.iconPath != null ? Image.asset(app.iconPath!, fit: BoxFit.cover) : const Icon(Icons.shop_two_rounded, color: Colors.white, size: 40),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              const Text('Abdur Rahman', style: TextStyle(color: AppTheme.primaryAccent, fontSize: 14, fontWeight: FontWeight.w500)),
                              const Text('Verified by Portfolio Protect', style: TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('${app.rating} ★', 'Reviews'),
                        _buildStat(app.size, 'Size'),
                        _buildStat('3+', 'Rated for 3+'),
                        _buildStat(app.downloads, 'Downloads'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _handleDownload(app),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Install', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text('About this app', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(app.description, style: const TextStyle(color: Colors.white70, height: 1.5)),
                    const SizedBox(height: 24),
                    const Text('Screenshots', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        itemBuilder: (context, index) => Container(
                          width: 110,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBgSecondary,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white10),
                            image: app.screenshots != null && app.screenshots!.length > index
                                ? DecorationImage(image: AssetImage(app.screenshots![index]), fit: BoxFit.cover)
                                : null,
                          ),
                          child: app.screenshots == null ? const Icon(Icons.image_outlined, color: Colors.white24) : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text('What\'s new', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text(
                      '• Performance improvements and bug fixes.\n• New user interface enhancements.\n• Added support for latest Android versions.',
                      style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
                    ),
                    const SizedBox(height: 32),
                    _buildDeveloperContact(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeveloperContact() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBgSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Developer contact', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _contactItem(Icons.language, 'Website', 'https://github.com/dev-abdurrahman'),
          _contactItem(Icons.email_outlined, 'Email', 'abdurrahman@example.com'),
          _contactItem(Icons.location_on_outlined, 'Address', 'Dhaka, Bangladesh'),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.white60),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildFeaturedBanner() {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage('assets/images/about-photo.png'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Featured: Modern Flutter Apps', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Experience premium mobile experiences', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      backgroundColor: AppTheme.cardBg,
      selectedItemColor: AppTheme.primaryAccent,
      unselectedItemColor: Colors.white60,
      type: BottomNavigationBarType.fixed,
      currentIndex: 1,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.games_outlined), label: 'Games'),
        BottomNavigationBarItem(icon: Icon(Icons.apps), label: 'Apps'),
        BottomNavigationBarItem(icon: Icon(Icons.local_offer_outlined), label: 'Offers'),
        BottomNavigationBarItem(icon: Icon(Icons.book_outlined), label: 'Books'),
      ],
    );
  }

  void _handleDownload(ProjectModel app) async {
    if (app.apkUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('APK not available for this app yet.')),
      );
      return;
    }

    final String url = app.apkUrl!;
    
    try {
      if (url.startsWith('assets/')) {
        final String webPath = 'assets/$url'; 
        final Uri uri = Uri.parse(webPath);
        
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          final String absolutePath = Uri.base.resolve(webPath).toString();
          await launchUrl(Uri.parse(absolutePath), mode: LaunchMode.externalApplication);
        }
      } else {
        final Uri uri = Uri.parse(url);
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          throw Exception('Could not launch $url');
        }
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Download failed. Please check your connection or try again later.'),
            action: SnackBarAction(label: 'Retry', onPressed: () => _handleDownload(app)),
          ),
        );
      }
    }
  }
}
