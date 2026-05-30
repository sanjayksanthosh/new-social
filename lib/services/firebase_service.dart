import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/post.dart';
import '../models/story.dart';
import '../models/user.dart';
import '../models/user_mission.dart';
import '../models/badge.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Auth helpers
  static User? get currentAuthUser => _auth.currentUser;
  static String? get currentUserId => _auth.currentUser?.uid;

  // Auth
  static Future<UserCredential> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    print('[Firebase] Signing up: email=$email, username=$username');
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create profile in Firestore
    await _db.collection('users').doc(credential.user!.uid).set({
      'username': username,
      'bio': '',
      'profileImageUrl': '',
      'followers': 0,
      'following': 0,
      'postsCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('[Firebase] Profile created for $username');

    return credential;
  }

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    print('[Firebase] Signing in: email=$email');
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    print('[Firebase] Signing out');
    await _auth.signOut();
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    print('[Firebase] Sending password reset email to $email');
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Profiles
  static Future<UserModel?> getCurrentUser() async {
    final id = currentUserId;
    if (id == null) {
      print('[Firebase] getCurrentUser: No current user ID');
      return null;
    }
    return getUserById(id);
  }

  static Future<UserModel?> getUserById(String id) async {
    try {
      final doc = await _db.collection('users').doc(id).get();
      if (!doc.exists) {
        print('[Firebase] getUserById: User $id not found');
        return null;
      }
      final data = doc.data()!;
      print('[Firebase] getUserById: Found user ${data['username']}');
      return UserModel(
        id: id,
        username: data['username'] as String? ?? '',
        profileImageUrl: data['profileImageUrl'] as String? ?? '',
        bio: data['bio'] as String? ?? '',
        followers: data['followers'] as int? ?? 0,
        following: data['following'] as int? ?? 0,
        postsCount: data['postsCount'] as int? ?? 0,
        fameScore: data['fameScore'] as int? ?? 0,
        level: data['level'] as int? ?? 1,
      );
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getUserById failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<List<UserModel>> searchUsers(String query) async {
    try {
      // Firestore doesn't support ILIKE, use prefix match
      final snapshot = await _db
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserModel(
          id: doc.id,
          username: data['username'] as String? ?? '',
          profileImageUrl: data['profileImageUrl'] as String? ?? '',
          bio: data['bio'] as String? ?? '',
          followers: data['followers'] as int? ?? 0,
          following: data['following'] as int? ?? 0,
          postsCount: data['postsCount'] as int? ?? 0,
          fameScore: data['fameScore'] as int? ?? 0,
          level: data['level'] as int? ?? 1,
        );
      }).toList();
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: searchUsers failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<void> updateProfile({
    String? username,
    String? bio,
    String? profileImageUrl,
  }) async {
    final id = currentUserId;
    if (id == null) return;

    final updates = <String, dynamic>{};
    if (username != null) updates['username'] = username;
    if (bio != null) updates['bio'] = bio;
    if (profileImageUrl != null) updates['profileImageUrl'] = profileImageUrl;

    await _db.collection('users').doc(id).update(updates);
    print('[Firebase] Profile updated');
  }

  // Posts
  static Future<List<Post>> getFeedPosts() async {
    try {
      final snapshot = await _db
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .get();
      print('[Firebase] getFeedPosts: Found ${snapshot.docs.length} posts');
      return await _enrichPosts(snapshot.docs);
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getFeedPosts failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<List<Post>> getUserPosts(String userId) async {
    try {
      final snapshot = await _db
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      print(
        '[Firebase] getUserPosts: Found ${snapshot.docs.length} posts for user $userId',
      );
      return await _enrichPosts(snapshot.docs);
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getUserPosts failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<List<Post>> getExplorePosts() async {
    try {
      final snapshot = await _db
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      print('[Firebase] getExplorePosts: Found ${snapshot.docs.length} posts');
      return await _enrichPosts(snapshot.docs);
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getExplorePosts failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<List<Post>> _enrichPosts(List<DocumentSnapshot> docs) async {
    final currentId = currentUserId;
    final likedPostIds = <String>{};

    if (currentId != null) {
      final likesSnapshot = await _db
          .collection('likes')
          .where('userId', isEqualTo: currentId)
          .get();
      likedPostIds.addAll(
        likesSnapshot.docs.map((doc) => doc['postId'] as String),
      );
    }

    final posts = <Post>[];
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final userId = data['userId'] as String;

      // Fetch user for this post
      UserModel? user;
      try {
        user = await getUserById(userId);
      } catch (_) {}

      if (user == null) {
        user = UserModel(id: userId, username: 'unknown', profileImageUrl: '');
      }

      final likesCount = data['likesCount'] as int? ?? 0;
      final commentsCount = data['commentsCount'] as int? ?? 0;

      posts.add(
        Post(
          id: doc.id,
          user: user,
          imageUrl: data['imageUrl'] as String? ?? '',
          caption: data['caption'] as String? ?? '',
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          likesCount: likesCount,
          isLiked: likedPostIds.contains(doc.id),
          commentsCount: commentsCount,
          fameScore: likesCount * 3 + commentsCount * 2,
        ),
      );
    }

    return posts;
  }

  static Future<Post> createPost({
    required String imageUrl,
    required String caption,
  }) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('Not authenticated');

    try {
      print('[Firebase] createPost: userId=$userId');
      final docRef = await _db.collection('posts').add({
        'userId': userId,
        'imageUrl': imageUrl,
        'caption': caption,
        'likesCount': 0,
        'commentsCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Increment postsCount on user profile
      await _db.collection('users').doc(userId).update({
        'postsCount': FieldValue.increment(1),
      });

      final user = await getUserById(userId);
      print('[Firebase] createPost: Created post ${docRef.id}');

      return Post(
        id: docRef.id,
        user:
            user ??
            UserModel(id: userId, username: 'unknown', profileImageUrl: ''),
        imageUrl: imageUrl,
        caption: caption,
        createdAt: DateTime.now(),
        likesCount: 0,
        isLiked: false,
        commentsCount: 0,
        fameScore: 0,
      );
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: createPost failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<void> toggleLike(String postId, bool isLiked) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('Not authenticated');

    try {
      if (isLiked) {
        print('[Firebase] toggleLike: Removing like on post $postId');
        // Find and delete the like document
        final snapshot = await _db
            .collection('likes')
            .where('userId', isEqualTo: userId)
            .where('postId', isEqualTo: postId)
            .get();
        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
        // Decrement likes count
        await _db.collection('posts').doc(postId).update({
          'likesCount': FieldValue.increment(-1),
        });
      } else {
        print('[Firebase] toggleLike: Adding like on post $postId');
        await _db.collection('likes').add({
          'userId': userId,
          'postId': postId,
          'createdAt': FieldValue.serverTimestamp(),
        });
        // Increment likes count
        await _db.collection('posts').doc(postId).update({
          'likesCount': FieldValue.increment(1),
        });
      }
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: toggleLike failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  // Stories
  static Future<List<Story>> getStories() async {
    try {
      final now = DateTime.now();
      final snapshot = await _db
          .collection('stories')
          .where('expiresAt', isGreaterThan: now)
          .orderBy('expiresAt', descending: false)
          .orderBy('createdAt', descending: true)
          .get();
      print(
        '[Firebase] getStories: Found ${snapshot.docs.length} active stories',
      );

      final currentId = currentUserId;
      final viewedStoryIds = <String>{};

      if (currentId != null) {
        final viewsSnapshot = await _db
            .collection('storyViews')
            .where('userId', isEqualTo: currentId)
            .get();
        viewedStoryIds.addAll(
          viewsSnapshot.docs.map((doc) => doc['storyId'] as String),
        );
      }

      final stories = <Story>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final userId = data['userId'] as String;

        UserModel? user;
        try {
          user = await getUserById(userId);
        } catch (_) {}

        if (user == null) {
          user = UserModel(
            id: userId,
            username: 'unknown',
            profileImageUrl: '',
          );
        }

        stories.add(
          Story(
            id: doc.id,
            user: user,
            imageUrl: data['imageUrl'] as String? ?? '',
            createdAt:
                (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            isViewed: viewedStoryIds.contains(doc.id),
          ),
        );
      }

      return stories;
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getStories failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<void> markStoryViewed(String storyId) async {
    final userId = currentUserId;
    if (userId == null) return;

    await _db.collection('storyViews').add({
      'storyId': storyId,
      'userId': userId,
      'viewedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<Story> createStory(String imageUrl) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('Not authenticated');

    final expiresAt = DateTime.now().add(const Duration(hours: 24));

    final docRef = await _db.collection('stories').add({
      'userId': userId,
      'imageUrl': imageUrl,
      'expiresAt': expiresAt,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final user = await getUserById(userId);

    return Story(
      id: docRef.id,
      user:
          user ??
          UserModel(id: userId, username: 'unknown', profileImageUrl: ''),
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
  }

  // Follows
  static Future<bool> isFollowing(String userId) async {
    final currentId = currentUserId;
    if (currentId == null) return false;

    final snapshot = await _db
        .collection('follows')
        .where('followerId', isEqualTo: currentId)
        .where('followingId', isEqualTo: userId)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  static Future<void> followUser(String userId) async {
    final currentId = currentUserId;
    if (currentId == null) return;

    await _db.collection('follows').add({
      'followerId': currentId,
      'followingId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update counts
    await _db.collection('users').doc(currentId).update({
      'following': FieldValue.increment(1),
    });
    await _db.collection('users').doc(userId).update({
      'followers': FieldValue.increment(1),
    });
  }

  static Future<void> unfollowUser(String userId) async {
    final currentId = currentUserId;
    if (currentId == null) return;

    final snapshot = await _db
        .collection('follows')
        .where('followerId', isEqualTo: currentId)
        .where('followingId', isEqualTo: userId)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Update counts
    await _db.collection('users').doc(currentId).update({
      'following': FieldValue.increment(-1),
    });
    await _db.collection('users').doc(userId).update({
      'followers': FieldValue.increment(-1),
    });
  }

  // Storage
  static Future<String> uploadImage(File file, String path) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final fullPath = '$path/$fileName';
      print('[Firebase] uploadImage: Uploading to $fullPath');

      final ref = _storage.ref().child(fullPath);
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      print('[Firebase] uploadImage: Uploaded to $url');
      return url;
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: uploadImage failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  // Fame & Top Posts
  static Future<List<Post>> getTopPosts() async {
    try {
      final snapshot = await _db
          .collection('posts')
          .orderBy('fameScore', descending: true)
          .limit(50)
          .get();
      return await _enrichPosts(snapshot.docs);
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getTopPosts failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  // Fame & Leaderboard
  static Future<List<UserModel>> getLeaderboard() async {
    try {
      final snapshot = await _db
          .collection('users')
          .orderBy('fameScore', descending: true)
          .limit(50)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserModel(
          id: doc.id,
          username: data['username'] as String? ?? '',
          profileImageUrl: data['profileImageUrl'] as String? ?? '',
          bio: data['bio'] as String? ?? '',
          followers: data['followers'] as int? ?? 0,
          following: data['following'] as int? ?? 0,
          postsCount: data['postsCount'] as int? ?? 0,
          fameScore: data['fameScore'] as int? ?? 0,
          level: data['level'] as int? ?? 1,
        );
      }).toList();
    } catch (e, stackTrace) {
      print('[Firebase] ERROR: getLeaderboard failed: $e');
      print('[Firebase] StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<void> updateFameScore(String userId, int score) async {
    try {
      int level = 1;
      if (score >= 1000) level = 10;
      else if (score >= 500) level = 7;
      else if (score >= 250) level = 5;
      else if (score >= 100) level = 3;

      await _db.collection('users').doc(userId).update({
        'fameScore': score,
        'level': level,
      });
    } catch (e) {
      print('[Firebase] ERROR: updateFameScore failed: $e');
    }
  }

  // Missions
  static Future<List<UserMission>> getUserMissions() async {
    final userId = currentUserId;
    if (userId == null) return [];

    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('missions')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserMission.fromJson({
          ...data,
          'missionId': doc.id,
        });
      }).toList();
    } catch (e) {
      print('[Firebase] ERROR: getUserMissions failed: $e');
      return [];
    }
  }

  static Future<void> saveUserMission(UserMission mission) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('missions')
          .doc(mission.missionId)
          .set(mission.toJson());
    } catch (e) {
      print('[Firebase] ERROR: saveUserMission failed: $e');
    }
  }

  static Future<void> claimMissionReward(String missionId) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('missions')
          .doc(missionId)
          .update({'claimed': true});
    } catch (e) {
      print('[Firebase] ERROR: claimMissionReward failed: $e');
    }
  }

  // Badges
  static Future<List<Badge>> getUserBadges() async {
    final userId = currentUserId;
    if (userId == null) return [];

    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('badges')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Badge(
          id: doc.id,
          name: data['name'] as String? ?? '',
          description: data['description'] as String? ?? '',
          icon: data['icon'] as String? ?? 'trophy',
          requirement: data['requirement'] as String? ?? '',
        );
      }).toList();
    } catch (e) {
      print('[Firebase] ERROR: getUserBadges failed: $e');
      return [];
    }
  }

  static Future<void> awardBadge(Badge badge) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      final existing = await _db
          .collection('users').doc(userId)
          .collection('badges').doc(badge.id)
          .get();
      if (existing.exists) return;

      await _db
          .collection('users').doc(userId)
          .collection('badges').doc(badge.id)
          .set({
        'name': badge.name,
        'description': badge.description,
        'icon': badge.icon,
        'requirement': badge.requirement,
        'earnedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('[Firebase] ERROR: awardBadge failed: $e');
    }
  }

  // Seed test data
  static Future<void> seedTestData() async {
    final currentId = currentUserId;
    if (currentId == null) {
      print('[Firebase] seedTestData: No current user, skipping');
      return;
    }

    // Check if already seeded
    final seedDoc = await _db.collection('_meta').doc('seeded').get();
    if (seedDoc.exists) {
      print('[Firebase] seedTestData: Already seeded, skipping');
      return;
    }

    print('[Firebase] seedTestData: Seeding test data...');

    // Create test user profiles (virtual users without auth accounts)
    final testUsers = [
      {
        'id': 'test_user_alex',
        'username': 'alex_creates',
        'bio': 'Digital artist & creative soul ✨',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        'followers': 234,
        'following': 156,
        'postsCount': 3,
      },
      {
        'id': 'test_user_sarah',
        'username': 'sarah.travels',
        'bio': 'Exploring the world one city at a time 🌍',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
        'followers': 1289,
        'following': 432,
        'postsCount': 3,
      },
      {
        'id': 'test_user_mike',
        'username': 'mike_fitlife',
        'bio': 'Fitness coach | Healthy living 💪',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        'followers': 567,
        'following': 210,
        'postsCount': 2,
      },
      {
        'id': 'test_user_emma',
        'username': 'emma.codes',
        'bio': 'Full-stack dev | Open source enthusiast',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
        'followers': 892,
        'following': 310,
        'postsCount': 5,
      },
      {
        'id': 'test_user_jake',
        'username': 'jake_adventures',
        'bio': 'Outdoor explorer & photographer',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
        'followers': 1560,
        'following': 520,
        'postsCount': 8,
      },
      {
        'id': 'test_user_luna',
        'username': 'luna_art',
        'bio': 'Watercolor artist | Dreamer',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
        'followers': 345,
        'following': 180,
        'postsCount': 4,
      },
      {
        'id': 'test_user_leo',
        'username': 'leo_fitness',
        'bio': 'Personal trainer | Nutrition tips',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
        'followers': 720,
        'following': 290,
        'postsCount': 6,
      },
      {
        'id': 'test_user_ava',
        'username': 'ava_beauty',
        'bio': 'Makeup artist & skincare lover',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=150',
        'followers': 2100,
        'following': 410,
        'postsCount': 12,
      },
      {
        'id': 'test_user_noah',
        'username': 'noah_music',
        'bio': 'Guitarist | Producing beats',
        'profileImageUrl':
            'https://images.unsplash.com/photo-1569913486515-b74bf7751574?w=150',
        'followers': 480,
        'following': 220,
        'postsCount': 3,
      },
    ];

    for (final u in testUsers) {
      final id = u['id'] as String;
      final followers = u['followers'] as int;
      final postsCount = u['postsCount'] as int;
      final fameScore = followers * 5 + postsCount * 10;
      int level = 1;
      if (fameScore >= 1000) level = 10;
      else if (fameScore >= 500) level = 7;
      else if (fameScore >= 250) level = 5;
      else if (fameScore >= 100) level = 3;

      await _db.collection('users').doc(id).set({
        'username': u['username'],
        'bio': u['bio'],
        'profileImageUrl': u['profileImageUrl'],
        'followers': followers,
        'following': u['following'],
        'postsCount': postsCount,
        'fameScore': fameScore,
        'level': level,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // Create test posts
    final testPosts = [
      {
        'userId': 'test_user_alex',
        'imageUrl':
            'https://images.unsplash.com/photo-1547826039-bfc35e0f1ea8?w=800',
        'caption': 'New artwork coming together 🎨 What do you think?',
        'likesCount': 45,
        'commentsCount': 12,
      },
      {
        'userId': 'test_user_sarah',
        'imageUrl':
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
        'caption': 'Paradise found 🏖️ This beach was absolutely incredible!',
        'likesCount': 234,
        'commentsCount': 34,
      },
      {
        'userId': 'test_user_mike',
        'imageUrl':
            'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800',
        'caption': 'Morning workout done ✅ No excuses, just results!',
        'likesCount': 89,
        'commentsCount': 7,
      },
      {
        'userId': 'test_user_alex',
        'imageUrl':
            'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=800',
        'caption': 'Behind the scenes of my latest project 🖌️',
        'likesCount': 67,
        'commentsCount': 9,
      },
      {
        'userId': 'test_user_sarah',
        'imageUrl':
            'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
        'caption': 'Lost in the streets of Kyoto 🏯 Japan is magical',
        'likesCount': 312,
        'commentsCount': 45,
      },
      {
        'userId': currentId,
        'imageUrl':
            'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=800',
        'caption': 'My first post on Fameme! 🎉',
        'likesCount': 14,
        'commentsCount': 3,
      },
      {
        'userId': 'test_user_mike',
        'imageUrl':
            'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800',
        'caption': 'Consistency is key 🔑 Day 100 of the fitness journey!',
        'likesCount': 156,
        'commentsCount': 22,
      },
      {
        'userId': 'test_user_alex',
        'imageUrl':
            'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?w=800',
        'caption': 'Art is not what you see, but what you make others see 🌈',
        'likesCount': 91,
        'commentsCount': 15,
      },
      {
        'userId': 'test_user_sarah',
        'imageUrl':
            'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800',
        'caption': 'Lake life 🏔️ Sometimes you just need to escape the city',
        'likesCount': 189,
        'commentsCount': 28,
      },
      {
        'userId': 'test_user_emma',
        'imageUrl':
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=800',
        'caption': 'Late night coding session 💻✨',
        'likesCount': 134,
        'commentsCount': 18,
      },
      {
        'userId': 'test_user_jake',
        'imageUrl':
            'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
        'caption': 'Summit achieved! The view is unreal 🏔️',
        'likesCount': 278,
        'commentsCount': 36,
      },
      {
        'userId': 'test_user_luna',
        'imageUrl':
            'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=800',
        'caption': 'New painting finished! What do you think? 🎨',
        'likesCount': 92,
        'commentsCount': 14,
      },
      {
        'userId': 'test_user_leo',
        'imageUrl':
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
        'caption': 'Leg day never skips you 💪',
        'likesCount': 145,
        'commentsCount': 11,
      },
      {
        'userId': 'test_user_ava',
        'imageUrl':
            'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800',
        'caption': 'New palette drop! obsessed with these shades 💄',
        'likesCount': 412,
        'commentsCount': 52,
      },
      {
        'userId': 'test_user_noah',
        'imageUrl':
            'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=800',
        'caption': 'New track dropping next week 🎸 stay tuned',
        'likesCount': 76,
        'commentsCount': 9,
      },
    ];

    for (final post in testPosts) {
      await _db.collection('posts').add({
        ...post,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // Create test stories
    final testStories = [
      {
        'userId': 'test_user_alex',
        'imageUrl':
            'https://images.unsplash.com/photo-1547826039-bfc35e0f1ea8?w=600',
      },
      {
        'userId': 'test_user_sarah',
        'imageUrl':
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=600',
      },
      {
        'userId': 'test_user_mike',
        'imageUrl':
            'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600',
      },
      {
        'userId': 'test_user_emma',
        'imageUrl':
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600',
      },
      {
        'userId': 'test_user_jake',
        'imageUrl':
            'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=600',
      },
      {
        'userId': 'test_user_luna',
        'imageUrl':
            'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=600',
      },
      {
        'userId': 'test_user_ava',
        'imageUrl':
            'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=600',
      },
    ];

    for (final story in testStories) {
      await _db.collection('stories').add({
        ...story,
        'expiresAt': DateTime.now().add(const Duration(hours: 24)),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // Mark as seeded
    await _db.collection('_meta').doc('seeded').set({
      'seededAt': FieldValue.serverTimestamp(),
      'userId': currentId,
    });

    print(
      '[Firebase] seedTestData: Done! Seeded ${testUsers.length} users, ${testPosts.length} posts, ${testStories.length} stories',
    );
  }
}
