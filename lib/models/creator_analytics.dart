class CreatorAnalytics {
  final double totalRevenue;
  final int totalImpressions;
  final double engagementRate;
  final int totalLikes;
  final int totalComments;
  final int followersGained;
  final int profileVisits;
  final List<WeeklyData> weeklyRevenue;
  final List<TopPost> topPosts;

  CreatorAnalytics({
    required this.totalRevenue,
    required this.totalImpressions,
    required this.engagementRate,
    required this.totalLikes,
    required this.totalComments,
    required this.followersGained,
    required this.profileVisits,
    required this.weeklyRevenue,
    required this.topPosts,
  });
}

class WeeklyData {
  final String day;
  final double revenue;

  WeeklyData({required this.day, required this.revenue});
}

class TopPost {
  final String imageUrl;
  final int likes;
  final int comments;
  final double revenue;

  TopPost({
    required this.imageUrl,
    required this.likes,
    required this.comments,
    required this.revenue,
  });
}
