import '../models/post.dart';
import '../models/user.dart';

class MockService {
  static final User currentUser = User(
    id: '1',
    username: 'alex_designer',
    profileImageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400',
    bio: 'Visual Explorer | UI/UX Enthusiast | Flutter Dev',
    followers: 1240,
    following: 450,
    postsCount: 12,
  );

  static List<User> getMockUsers() {
    return [
      User(
        id: '2',
        username: 'sara_vlogs',
        profileImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      ),
      User(
        id: '3',
        username: 'tech_guru',
        profileImageUrl: 'https://images.unsplash.com/photo-1599566150163-29194dcaad36?w=400',
      ),
      User(
        id: '4',
        username: 'nature_pics',
        profileImageUrl: 'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=400',
      ),
    ];
  }

  static List<Post> getMockPosts() {
    final users = getMockUsers();
    return [
      Post(
        id: 'p1',
        user: users[0],
        imageUrl: 'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba?w=800',
        caption: 'A beautiful day in the mountains! 🏔️ #nature #explore',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likesCount: 245,
        commentsCount: 18,
      ),
      Post(
        id: 'p2',
        user: users[1],
        imageUrl: 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800',
        caption: 'Coding session in full swing. 💻✨ #flutter #programming',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likesCount: 120,
        commentsCount: 5,
      ),
      Post(
        id: 'p3',
        user: users[2],
        imageUrl: 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800',
        caption: 'Golden hour vibes. 🌅 #sunset #photography',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        likesCount: 532,
        commentsCount: 42,
      ),
    ];
  }
}
