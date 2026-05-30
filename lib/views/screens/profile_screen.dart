import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/creator_analytics.dart';
import '../../models/daily_mission.dart';
import '../../models/post.dart';
import '../../viewmodels/fame_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../widgets/creator_dashboard.dart';
import '../widgets/mission_card.dart';
import '../widgets/badge_grid.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock analytics data
  final CreatorAnalytics _analytics = CreatorAnalytics(
    totalRevenue: 1247.83,
    totalImpressions: 45230,
    engagementRate: 6.8,
    totalLikes: 3241,
    totalComments: 487,
    followersGained: 156,
    profileVisits: 2890,
    weeklyRevenue: [
      WeeklyData(day: 'Mon', revenue: 42.50),
      WeeklyData(day: 'Tue', revenue: 78.30),
      WeeklyData(day: 'Wed', revenue: 55.10),
      WeeklyData(day: 'Thu', revenue: 120.00),
      WeeklyData(day: 'Fri', revenue: 95.60),
      WeeklyData(day: 'Sat', revenue: 145.20),
      WeeklyData(day: 'Sun', revenue: 88.40),
    ],
    topPosts: [
      TopPost(
        imageUrl:
            'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=300',
        likes: 234,
        comments: 45,
        revenue: 89.50,
      ),
      TopPost(
        imageUrl:
            'https://images.unsplash.com/photo-1547826039-bfc35e0f1ea8?w=300',
        likes: 189,
        comments: 32,
        revenue: 67.20,
      ),
      TopPost(
        imageUrl:
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=300',
        likes: 156,
        comments: 28,
        revenue: 52.80,
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().fetchProfile();
      context.read<FameViewModel>().fetchAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(LucideIcons.settings),
              title: const Text('Settings'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(LucideIcons.bookmark),
              title: const Text('Saved Posts'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: Icon(LucideIcons.logOut, color: Colors.red[400]),
              title: Text('Sign Out', style: TextStyle(color: Colors.red[400])),
              onTap: () async {
                Navigator.of(context).pop();
                await context.read<ProfileViewModel>().signOut();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ProfileViewModel>(
          builder: (context, vm, _) => Text(vm.user?.username ?? 'Profile'),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.menu),
            onPressed: _showOptions,
          ),
        ],
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = viewModel.user;
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.userX, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Could not load profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => viewModel.fetchProfile(),
                    icon: const Icon(LucideIcons.refreshCw, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // Profile header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildAvatar(user.profileImageUrl),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatColumn('Posts', user.postsCount),
                                _buildStatColumn('Followers', user.followers),
                                _buildStatColumn('Following', user.following),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (user.bio.isNotEmpty)
                        Text(
                          user.bio,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14,
                          ),
                        )
                      else
                        Text(
                          'No bio yet',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                        ),
                      const SizedBox(height: 12),
                      // Fame score & level row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.star, size: 14, color: Colors.amber[700]),
                                const SizedBox(width: 4),
                                Text(
                                  '${user.fameScore > 0 ? user.fameScore : user.computedFameScore}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Colors.amber[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Lvl ${user.level}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Edit Profile'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Share Profile'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Tab bar
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    controller: _tabController,
                    tabs: [
                      Tab(icon: Icon(LucideIcons.layoutGrid), text: 'Posts'),
                      Tab(icon: Icon(LucideIcons.barChart3), text: 'Creator'),
                      Tab(icon: Icon(LucideIcons.star), text: 'Fame'),
                    ],
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),

              // Tab content
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Posts tab
                    viewModel.userPosts.isEmpty
                        ? _buildEmptyPostsState(context)
                        : GridView.builder(
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 2,
                                  mainAxisSpacing: 2,
                                ),
                            itemCount: viewModel.userPosts.length,
                            itemBuilder: (context, index) {
                              final post = viewModel.userPosts[index];
                              return GestureDetector(
                                onTap: () => _showPostDetail(context, post),
                                child: CachedNetworkImage(
                                  imageUrl: post.imageUrl,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      LucideIcons.image,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                    // Creator dashboard tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 16, bottom: 24),
                      child: CreatorDashboard(analytics: _analytics),
                    ),

                    // Fame tab
                    _buildProfileFameTab(context),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String imageUrl) {
    if (imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 40,
        backgroundImage: CachedNetworkImageProvider(imageUrl),
      );
    }
    return CircleAvatar(
      radius: 40,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        LucideIcons.user,
        size: 32,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildEmptyPostsState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[300]!, width: 2),
              ),
              child: Icon(
                LucideIcons.camera,
                size: 36,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Posts Yet',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'When you share photos and videos,\nthey\'ll appear on your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileFameTab(BuildContext context) {
    return Consumer<FameViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final completed = vm.userMissions.where((m) => m.completed).length;
        final total = vm.userMissions.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fame score card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.star, color: Colors.white.withValues(alpha: 0.8), size: 20),
                        const SizedBox(width: 6),
                        Text(
                          'Fame Score',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${vm.totalFameScore}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed / $total missions completed',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Missions section
              Row(
                children: [
                  Icon(LucideIcons.zap, size: 18, color: Colors.orange[700]),
                  const SizedBox(width: 6),
                  const Text('Daily Missions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(dailyMissions.length, (i) {
                final mission = dailyMissions[i];
                final userMission = i < vm.userMissions.length ? vm.userMissions[i] : null;
                if (userMission == null) return const SizedBox.shrink();
                return MissionCard(
                  mission: mission,
                  userMission: userMission,
                  onClaim: () => vm.claimReward(mission.id),
                );
              }),
              const SizedBox(height: 20),

              // Badges section
              Row(
                children: [
                  Icon(LucideIcons.trophy, size: 18, color: Colors.amber[700]),
                  const SizedBox(width: 6),
                  Text('Badges', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  Text(
                    '${vm.earnedBadges.length} earned',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (vm.earnedBadges.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    children: [
                      Icon(LucideIcons.trophy, size: 32, color: Colors.grey[300]),
                      const SizedBox(height: 6),
                      Text('Complete missions to earn badges', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: vm.earnedBadges.length,
                  itemBuilder: (_, i) => EarnedBadgeTile(badge: vm.earnedBadges[i]),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatColumn(String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  void _showPostDetail(BuildContext context, Post post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 8),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // User info row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: post.user.profileImageUrl.isNotEmpty
                          ? CachedNetworkImageProvider(post.user.profileImageUrl)
                          : null,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: post.user.profileImageUrl.isEmpty
                          ? Icon(LucideIcons.user, size: 16, color: Theme.of(context).colorScheme.primary)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        post.user.username,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                    IconButton(
                      icon: Icon(LucideIcons.x, size: 22, color: Colors.grey[600]),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              // Post image
              Expanded(
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(LucideIcons.image, size: 48, color: Colors.grey),
                  ),
                ),
              ),
              // Action row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.heart, size: 22, color: Colors.red[400]),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likesCount}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 20),
                        Icon(LucideIcons.messageCircle, size: 22, color: Colors.grey[500]),
                        const SizedBox(width: 6),
                        Text(
                          '${post.commentsCount}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                        ),
                        const Spacer(),
                        if (post.fameScore > 0 || post.computedFameScore > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.star, size: 13, color: Colors.amber[700]),
                                const SizedBox(width: 3),
                                Text(
                                  '${post.fameScore > 0 ? post.fameScore : post.computedFameScore}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: Colors.amber[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (post.caption.isNotEmpty) ...[
                      Text(
                        post.caption,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.4),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _TabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) => false;
}
