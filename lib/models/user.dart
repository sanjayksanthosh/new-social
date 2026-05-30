class UserModel {
  final String id;
  final String username;
  final String profileImageUrl;
  final String bio;
  final int followers;
  final int following;
  final int postsCount;
  final int fameScore;
  final int level;

  UserModel({
    required this.id,
    required this.username,
    required this.profileImageUrl,
    this.bio = '',
    this.followers = 0,
    this.following = 0,
    this.postsCount = 0,
    this.fameScore = 0,
    this.level = 1,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      profileImageUrl: json['profile_image_url'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      postsCount: json['posts_count'] as int? ?? 0,
      fameScore: json['fameScore'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
    );
  }

  int get computedFameScore =>
      followers * 5 + postsCount * 10;
}
