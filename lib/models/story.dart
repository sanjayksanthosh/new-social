import 'user.dart';

class Story {
  final String id;
  final UserModel user;
  final String imageUrl;
  final DateTime createdAt;
  final bool isViewed;

  Story({
    required this.id,
    required this.user,
    required this.imageUrl,
    required this.createdAt,
    this.isViewed = false,
  });
}
