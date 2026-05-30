enum MissionType {
  like,
  comment,
  post,
  follow,
  share,
  trendEngage,
}

class DailyMission {
  final String id;
  final String title;
  final String description;
  final MissionType type;
  final int requirement;
  final int rewardPoints;
  final String iconAsset;
  final bool trendRelated;
  final String? trendTopic;

  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.requirement,
    required this.rewardPoints,
    this.iconAsset = 'zap',
    this.trendRelated = false,
    this.trendTopic,
  });

  factory DailyMission.fromJson(Map<String, dynamic> json) {
    return DailyMission(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: MissionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MissionType.like,
      ),
      requirement: json['requirement'] as int,
      rewardPoints: json['rewardPoints'] as int,
      iconAsset: json['iconAsset'] as String? ?? 'zap',
      trendRelated: json['trendRelated'] as bool? ?? false,
      trendTopic: json['trendTopic'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'type': type.name,
    'requirement': requirement,
    'rewardPoints': rewardPoints,
    'iconAsset': iconAsset,
    'trendRelated': trendRelated,
    'trendTopic': trendTopic,
  };
}

const List<DailyMission> dailyMissions = [
  DailyMission(
    id: 'mission_like',
    title: 'Like Posts',
    description: 'Like posts on your feed',
    type: MissionType.like,
    requirement: 5,
    rewardPoints: 50,
    iconAsset: 'heart',
  ),
  DailyMission(
    id: 'mission_comment',
    title: 'Comment',
    description: 'Leave thoughtful comments',
    type: MissionType.comment,
    requirement: 3,
    rewardPoints: 40,
    iconAsset: 'messageCircle',
  ),
  DailyMission(
    id: 'mission_post',
    title: 'Post a Photo',
    description: 'Share a moment with your followers',
    type: MissionType.post,
    requirement: 1,
    rewardPoints: 100,
    iconAsset: 'camera',
  ),
  DailyMission(
    id: 'mission_follow',
    title: 'Follow People',
    description: 'Discover and follow new creators',
    type: MissionType.follow,
    requirement: 2,
    rewardPoints: 30,
    iconAsset: 'userPlus',
  ),
  DailyMission(
    id: 'mission_trend_engage',
    title: 'Trending Engagement',
    description: 'Engage with trending posts in #nature',
    type: MissionType.trendEngage,
    requirement: 3,
    rewardPoints: 75,
    iconAsset: 'trendingUp',
    trendRelated: true,
    trendTopic: '#nature',
  ),
  DailyMission(
    id: 'mission_trend_post',
    title: 'Trending Topic',
    description: 'Post about today\'s trending topic',
    type: MissionType.post,
    requirement: 1,
    rewardPoints: 120,
    iconAsset: 'flame',
    trendRelated: true,
    trendTopic: 'Today\'s Trend',
  ),
];
