import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/daily_mission.dart';
import '../models/user_mission.dart';
import '../models/badge.dart';
import '../services/firebase_service.dart';
import '../services/mock_service.dart';

class FameViewModel extends ChangeNotifier {
  List<Post> _topPosts = [];
  List<UserMission> _userMissions = [];
  List<Badge> _earnedBadges = [];
  int _totalFameScore = 0;
  bool _isLoading = false;

  List<Post> get topPosts => _topPosts;
  List<UserMission> get userMissions => _userMissions;
  List<Badge> get earnedBadges => _earnedBadges;
  int get totalFameScore => _totalFameScore;
  bool get isLoading => _isLoading;

  List<Badge> get lockedBadges =>
      allBadges.where((b) => !_earnedBadges.any((e) => e.id == b.id)).toList();

  Future<void> fetchAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        fetchTopPosts(),
        fetchUserMissions(),
        fetchBadges(),
        fetchUserFameScore(),
      ]);
    } catch (e, stackTrace) {
      print('[Fame] ERROR: fetchAll failed: $e');
      print('[Fame] StackTrace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTopPosts() async {
    try {
      final data = await FirebaseService.getTopPosts();
      if (data.isNotEmpty) {
        _topPosts = data;
      } else {
        _topPosts = MockService.getMockTopPosts();
      }
    } catch (e) {
      print('[Fame] ERROR: fetchTopPosts failed, using mock data: $e');
      _topPosts = MockService.getMockTopPosts();
    }
  }

  Future<void> fetchUserMissions() async {
    try {
      final saved = await FirebaseService.getUserMissions();
      if (saved.isNotEmpty) {
        _userMissions = dailyMissions.map((dm) {
          final existing = saved.where((s) => s.missionId == dm.id).firstOrNull;
          if (existing != null) {
            existing.completed = existing.progress >= dm.requirement;
            return existing;
          }
          return UserMission(
            missionId: dm.id,
            requirement: dm.requirement,
            rewardPoints: dm.rewardPoints,
          );
        }).toList();
      } else {
        _userMissions = MockService.getMockUserMissions();
      }
    } catch (e) {
      print('[Fame] ERROR: fetchUserMissions failed, using mock data: $e');
      _userMissions = MockService.getMockUserMissions();
    }
  }

  Future<void> fetchBadges() async {
    try {
      final data = await FirebaseService.getUserBadges();
      if (data.isNotEmpty) {
        _earnedBadges = data;
      } else {
        _earnedBadges = MockService.getMockBadges();
      }
    } catch (e) {
      print('[Fame] ERROR: fetchBadges failed, using mock data: $e');
      _earnedBadges = MockService.getMockBadges();
    }
  }

  Future<void> fetchUserFameScore() async {
    try {
      final user = await FirebaseService.getCurrentUser();
      _totalFameScore = user?.fameScore ?? user?.computedFameScore ?? 6320;
    } catch (e) {
      print('[Fame] ERROR: fetchUserFameScore failed: $e');
      _totalFameScore = 6320;
    }
  }

  Future<void> incrementMissionProgress(String missionId) async {
    final index = _userMissions.indexWhere((m) => m.missionId == missionId);
    if (index == -1) return;

    final mission = _userMissions[index];
    if (mission.completed) return;

    mission.progress++;
    if (mission.progress >= mission.requirement) {
      mission.completed = true;
    }

    notifyListeners();
    await FirebaseService.saveUserMission(mission);
  }

  Future<void> claimReward(String missionId) async {
    final index = _userMissions.indexWhere((m) => m.missionId == missionId);
    if (index == -1) return;

    final mission = _userMissions[index];
    if (!mission.completed || mission.claimed) return;

    mission.claimed = true;
    _totalFameScore += mission.rewardPoints;
    notifyListeners();

    await FirebaseService.claimMissionReward(missionId);
    final currentUser = await FirebaseService.getCurrentUser();
    if (currentUser != null) {
      final existing = currentUser.fameScore;
      final userScore = existing > 0 ? existing : currentUser.computedFameScore;
      await FirebaseService.updateFameScore(currentUser.id, userScore + mission.rewardPoints);
    }

    await _checkAndAwardBadges();
  }

  Future<void> _checkAndAwardBadges() async {
    final earnedIds = _earnedBadges.map((b) => b.id).toSet();

    for (final badge in allBadges) {
      if (earnedIds.contains(badge.id)) continue;

      bool earned = false;
      switch (badge.id) {
        case 'badge_rising_star':
          earned = _totalFameScore >= 100;
          break;
        case 'badge_social_butterfly':
          final user = await FirebaseService.getCurrentUser();
          earned = (user?.following ?? 0) >= 10;
          break;
        case 'badge_content_creator':
          final user = await FirebaseService.getCurrentUser();
          earned = (user?.postsCount ?? 0) >= 5;
          break;
        case 'badge_trend_setter':
          final completedCount = _userMissions
              .where((m) => m.completed)
              .length;
          earned = completedCount >= 10;
          break;
        case 'badge_fame_legend':
          earned = _totalFameScore >= 1000;
          break;
        case 'badge_comment_king':
          break;
      }

      if (earned) {
        await FirebaseService.awardBadge(badge);
        _earnedBadges.add(badge);
        notifyListeners();
      }
    }
  }
}
