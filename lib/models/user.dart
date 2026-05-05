class User {
  final String id;
  final String username;
  final String profileImageUrl;
  final String bio;
  final int followers;
  final int following;
  final int postsCount;

  User({
    required this.id,
    required this.username,
    required this.profileImageUrl,
    this.bio = '',
    this.followers = 0,
    this.following = 0,
    this.postsCount = 0,
  });
}
