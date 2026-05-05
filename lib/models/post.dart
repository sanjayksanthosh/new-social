import 'user.dart';

class Post {
  final String id;
  final User user;
  final String imageUrl;
  final String caption;
  final DateTime createdAt;
  int likesCount;
  bool isLiked;
  final int commentsCount;

  Post({
    required this.id,
    required this.user,
    required this.imageUrl,
    required this.caption,
    required this.createdAt,
    this.likesCount = 0,
    this.isLiked = false,
    this.commentsCount = 0,
  });
}
