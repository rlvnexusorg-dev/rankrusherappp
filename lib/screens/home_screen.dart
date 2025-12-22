import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🔥 haptic
import 'package:go_router/go_router.dart';
import 'package:rank_rusher/models.dart';
import 'package:rank_rusher/services/firebase_service.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();

  String _searchQuery = '';
  int _currentBanner = 0;
  int _currentBottomIndex = 0;

  // 🔥 AI badge (fake unread count – later firebase se connect kar sakte ho)
  int _aiUnreadCount = 1;

  Timer? _bannerTimer;
  late AnimationController _bottomNavAnim;

  @override
  void initState() {
    super.initState();

    _bottomNavAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_pageController.hasClients) {
        _currentBanner = (_currentBanner + 1) % 5;
        _pageController.animateToPage(
          _currentBanner,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _bottomNavAnim.dispose();
    _searchController.dispose();
    _pageController.dispose();
    _bannerTimer?.cancel();
    super.dispose();
  }

  // ================= MAIN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RankRusher',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),

      drawer: _buildAnimatedDrawer(context),

      floatingActionButton: _glassFab(context),

      bottomNavigationBar: _buildAnimatedBottomNav(),

      body: ListView(
        children: [
          _onboardingBanner(),
          _buildBannerSlider(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSearchBar(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'All Subjects',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          _buildSubjects(),
        ],
      ),
    );
  }

  // ================= ONBOARDING =================

  Widget _onboardingBanner() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xff6a11cb), Color(0xff2575fc)],
          ),
        ),
        child: const Text(
          '🚀 Welcome to RankRusher!\nPrepare smarter. Learn faster.',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  // ================= FAB (AI + BADGE) =================

  Widget _glassFab(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact(); // 🔥 haptic
            setState(() => _aiUnreadCount = 0);
            context.go('/doubt-solver');
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.psychology, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Ask AI',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 🔥 BADGE
        if (_aiUnreadCount > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$_aiUnreadCount',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  // ================= BANNER =================

  Widget _buildBannerSlider() {
    return StreamBuilder<List<String>>(
      stream: FirebaseService.getBannerImages(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final banners = snapshot.data!;
        if (banners.isEmpty) return const SizedBox();

        return SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _currentBanner = i),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.network(banners[index], fit: BoxFit.cover),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ================= SEARCH =================

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search subjects, chapters...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ================= SUBJECTS =================

  Widget _buildSubjects() {
    return StreamBuilder<List<Subject>>(
      stream: FirebaseService.getSubjects(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final subjects = snapshot.data!
            .where((s) =>
                s.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 18,
            crossAxisSpacing: 18,
            childAspectRatio: 0.82,
          ),
          itemCount: subjects.length,
          itemBuilder: (context, index) =>
              _buildSubjectCard(subjects[index]),
        );
      },
    );
  }

  Widget _buildSubjectCard(Subject subject) {
    return GestureDetector(
      onTap: () => context.go('/subjects/${subject.id}'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(subject.thumbnail, fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black54, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Text(
                subject.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= BOTTOM NAV (RIPPLE + HAPTIC) =================

  Widget _buildAnimatedBottomNav() {
    return AnimatedBuilder(
      animation: _bottomNavAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 6 * (1 - _bottomNavAnim.value)),
          child: child,
        );
      },
      child: BottomNavigationBar(
        currentIndex: _currentBottomIndex,
        onTap: (i) {
          HapticFeedback.selectionClick(); // 🔥 haptic
          setState(() => _currentBottomIndex = i);
          _bottomNavAnim.forward(from: 0);

          if (i == 0) context.go('/');
          if (i == 1) context.go('/quiz');
          if (i == 2) context.go('/profile');
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz),
            label: 'Quiz',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ================= DRAWER =================

  Drawer _buildAnimatedDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff6a11cb), Color(0xff2575fc)],
              ),
            ),
            child: const Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'RankRusher\nA product by RLV Nexus',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),

          _drawerTile(Icons.code, 'GitHub', 'https://github.com/rlvnexus'),
          _drawerTile(Icons.chat, 'Chat Support', 'https://wa.me/+919304132912'),
          ListTile(
            leading: Stack(
              children: [
                const Icon(Icons.psychology),
                if (_aiUnreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            title: const Text('AI Chat'),
            onTap: () {
              setState(() => _aiUnreadCount = 0);
              context.go('/doubt-solver');
            },
          ),
          _drawerTile(Icons.lightbulb_outline, 'Feature Request',
              'https://rlvnexus.org/request'),

          const Spacer(),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Made with ❤️ in India',
              style: TextStyle(color: Colors.grey),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await FirebaseService.signOut();
              if (mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, String url) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () async {
        final uri = Uri.parse(url);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
    );
  }
}
