import 'user.dart';

class Post {
  final String id;
  final UserModel user;
  final String imageUrl;
  final String caption;
  final DateTime createdAt;
  int likesCount;
  bool isLiked;
  final int commentsCount;
  final int fameScore;

  Post({
    required this.id,
    required this.user,
    required this.imageUrl,
    required this.caption,
    required this.createdAt,
    this.likesCount = 0,
    this.isLiked = false,
    this.commentsCount = 0,
    this.fameScore = 0,
  });

  int get computedFameScore =>
      likesCount * 3 + commentsCount * 2;
}
