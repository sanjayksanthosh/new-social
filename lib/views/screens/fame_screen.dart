import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/daily_mission.dart';
import '../../viewmodels/fame_viewmodel.dart';
import '../widgets/top_post_card.dart';
import '../widgets/mission_card.dart';
import '../widgets/badge_grid.dart';

class FameScreen extends StatefulWidget {
  const FameScreen({super.key});

  @override
  State<FameScreen> createState() => _FameScreenState();
}

class _FameScreenState extends State<FameScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FameViewModel>().fetchAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fame'),
        actions: [
          Consumer<FameViewModel>(
            builder: (context, vm, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.star, size: 16, color: Colors.amber[700]),
                    const SizedBox(width: 4),
                    Text(
                      '${vm.totalFameScore}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: Colors.amber[800],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(LucideIcons.barChart3), text: 'Leaderboard'),
            Tab(icon: Icon(LucideIcons.zap), text: 'Missions'),
            Tab(icon: Icon(LucideIcons.trophy), text: 'Badges'),
          ],
          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
        ),
      ),
      body: Consumer<FameViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildLeaderboardTab(context, vm),
              _buildMissionsTab(context, vm),
              _buildBadgesTab(context, vm),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLeaderboardTab(BuildContext context, FameViewModel vm) {
    if (vm.topPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.barChart3, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No trending posts yet',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            Text(
              'Posts ranked by fame score appear here',
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.fetchTopPosts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: vm.topPosts.length,
        itemBuilder: (context, index) {
          return TopPostCard(post: vm.topPosts[index], rank: index + 1);
        },
      ),
    );
  }

  Widget _buildMissionsTab(BuildContext context, FameViewModel vm) {
    if (vm.userMissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.zap, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No missions available',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    final completed = vm.userMissions.where((m) => m.completed).length;
    final total = vm.userMissions.length;

    return RefreshIndicator(
      onRefresh: () => vm.fetchUserMissions(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(LucideIcons.zap, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily Progress',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed / $total missions',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 50,
                  height: 50,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: completed / total,
                        strokeWidth: 4,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                      Center(
                        child: Text(
                          '${(completed / total * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Complete missions to earn Fame Points!',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...List.generate(dailyMissions.length, (index) {
            final mission = dailyMissions[index];
            final userMission = vm.userMissions.isNotEmpty
                ? vm.userMissions[index]
                : null;
            if (userMission == null) return const SizedBox.shrink();
            return MissionCard(
              mission: mission,
              userMission: userMission,
              onClaim: () => vm.claimReward(mission.id),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBadgesTab(BuildContext context, FameViewModel vm) {
    final earned = vm.earnedBadges;
    final locked = vm.lockedBadges;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.trophy, size: 20, color: Colors.amber[700]),
              const SizedBox(width: 8),
              Text(
                'Earned (${earned.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (earned.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Icon(LucideIcons.trophy, size: 40, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Text(
                    'No badges yet',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Complete missions and grow your fame',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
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
              itemCount: earned.length,
              itemBuilder: (_, i) => EarnedBadgeTile(badge: earned[i]),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Icon(LucideIcons.lock, size: 20, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Text(
                'Locked (${locked.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.85,
            ),
            itemCount: locked.length,
            itemBuilder: (_, i) => LockedBadgeTile(badge: locked[i]),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
