import '../models/ad.dart';
import '../models/post.dart';
import '../models/story.dart';
import '../models/user.dart';
import '../models/user_mission.dart';
import '../models/daily_mission.dart';
import '../models/badge.dart';

class MockService {
  static final UserModel currentUser = UserModel(
    id: '1',
    username: 'alex_designer',
    profileImageUrl:
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400',
    bio: 'Visual Explorer | UI/UX Enthusiast | Flutter Dev',
    followers: 1240,
    following: 450,
    postsCount: 12,
    fameScore: 6320,
    level: 7,
  );

  static List<UserModel> getMockUsers() {
    return [
      UserModel(
        id: '2',
        username: 'sara_vlogs',
        profileImageUrl:
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      ),
      UserModel(
        id: '3',
        username: 'tech_guru',
        profileImageUrl:
            'https://images.unsplash.com/photo-1599566150163-29194dcaad36?w=400',
      ),
      UserModel(
        id: '4',
        username: 'nature_pics',
        profileImageUrl:
            'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=400',
      ),
      UserModel(
        id: '5',
        username: 'travel_diaries',
        profileImageUrl:
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      ),
    ];
  }

  static List<Story> getMockStories() {
    final users = getMockUsers();
    return [
      Story(
        id: 's1',
        user: users[0],
        imageUrl:
            'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=800',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      Story(
        id: 's2',
        user: users[1],
        imageUrl:
            'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Story(
        id: 's3',
        user: users[2],
        imageUrl:
            'https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?w=800',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      Story(
        id: 's4',
        user: users[3],
        imageUrl:
            'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=800',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
    ];
  }

  static List<Ad> getMockAds() {
    return [
      // Sponsored post-style ads (appear between posts, look like posts)
      Ad(
        id: 'ad_sp1',
        title: 'Upgrade Your Workspace',
        description:
            'Discover premium tools for designers and developers. Get 30% off your first month.',
        imageUrl:
            'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800',
        ctaText: 'Learn More',
        advertiser: 'DevTools Pro',
        advertiserAvatar:
            'https://images.unsplash.com/photo-1611532736597-de2d4265fba3?w=150',
        type: AdType.sponsored,
      ),
      Ad(
        id: 'ad_sp2',
        title: 'Travel the World for Less',
        description:
            'Book your next adventure with exclusive deals. Flights starting at \$99.',
        imageUrl:
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
        ctaText: 'Book Now',
        advertiser: 'FlyAway',
        advertiserAvatar:
            'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150',
        type: AdType.sponsored,
      ),
      // Overlay ads (small banner on top of a post)
      Ad(
        id: 'ad_ov1',
        title: 'Stay Fit - Free Trial',
        description: '',
        imageUrl: '',
        ctaText: 'Try Free',
        advertiser: 'FitLife App',
        type: AdType.overlay,
      ),
      Ad(
        id: 'ad_ov2',
        title: 'Shop Trends - 50% Off',
        description: '',
        imageUrl: '',
        ctaText: 'Shop Now',
        advertiser: 'TrendShop',
        type: AdType.overlay,
      ),
    ];
  }

  static List<Post> getMockTopPosts() {
    final users = getMockUsers();
    return [
      Post(
        id: 'top_1', user: UserModel(id: 'u1', username: 'ava_beauty', profileImageUrl: 'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400',
        caption: 'New palette drop! obsessed with these shades',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        likesCount: 412, commentsCount: 52, fameScore: 1340,
      ),
      Post(
        id: 'top_2', user: UserModel(id: 'u2', username: 'sarah.travels', profileImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
        caption: 'Paradise found! This beach was absolutely incredible!',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likesCount: 234, commentsCount: 34, fameScore: 770,
      ),
      Post(
        id: 'top_3', user: UserModel(id: 'u3', username: 'jake_adventures', profileImageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=400',
        caption: 'Summit achieved! The view is unreal',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likesCount: 278, commentsCount: 36, fameScore: 906,
      ),
      Post(
        id: 'top_4', user: UserModel(id: 'u4', username: 'sarah.travels', profileImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=400',
        caption: 'Lost in the streets of Kyoto - Japan is magical',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        likesCount: 312, commentsCount: 45, fameScore: 1026,
      ),
      Post(
        id: 'top_5', user: UserModel(id: 'u5', username: 'emma.codes', profileImageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=400',
        caption: 'Late night coding session',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        likesCount: 134, commentsCount: 18, fameScore: 438,
      ),
      Post(
        id: 'top_6', user: UserModel(id: 'u6', username: 'mike_fitlife', profileImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400',
        caption: 'Consistency is key - Day 100 of the fitness journey!',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        likesCount: 156, commentsCount: 22, fameScore: 512,
      ),
      Post(
        id: 'top_7', user: UserModel(id: 'u7', username: 'leo_fitness', profileImageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        caption: 'Leg day never skips you',
        createdAt: DateTime.now().subtract(const Duration(hours: 7)),
        likesCount: 145, commentsCount: 11, fameScore: 457,
      ),
      Post(
        id: 'top_8', user: UserModel(id: 'u8', username: 'alex_creates', profileImageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150'),
        imageUrl: 'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?w=400',
        caption: 'Art is not what you see, but what you make others see',
        createdAt: DateTime.now().subtract(const Duration(hours: 10)),
        likesCount: 91, commentsCount: 15, fameScore: 303,
      ),
    ];
  }

  static List<UserMission> getMockUserMissions() {
    return dailyMissions.map((dm) => UserMission(
      missionId: dm.id,
      requirement: dm.requirement,
      rewardPoints: dm.rewardPoints,
      progress: dm.id == 'mission_like' ? 3 : dm.id == 'mission_follow' ? 1 : 0,
      completed: dm.id == 'mission_like' || dm.id == 'mission_follow',
    )).toList();
  }

  static List<Badge> getMockBadges() {
    return [
      allBadges[0], // Rising Star
      allBadges[1], // Social Butterfly
    ];
  }

  static List<Post> getMockPosts() {
    final users = getMockUsers();
    return [
      Post(
        id: 'p1',
        user: users[0],
        imageUrl:
            'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba?w=800',
        caption: 'A beautiful day in the mountains! 🏔️ #nature #explore',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likesCount: 245,
        commentsCount: 18,
      ),
      Post(
        id: 'p2',
        user: users[1],
        imageUrl:
            'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800',
        caption: 'Coding session in full swing. 💻✨ #flutter #programming',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likesCount: 120,
        commentsCount: 5,
      ),
      Post(
        id: 'p3',
        user: users[2],
        imageUrl:
            'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800',
        caption: 'Golden hour vibes. 🌅 #sunset #photography',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        likesCount: 532,
        commentsCount: 42,
      ),
    ];
  }
}
