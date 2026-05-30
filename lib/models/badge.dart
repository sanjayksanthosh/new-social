class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String requirement;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requirement,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      requirement: json['requirement'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'icon': icon,
    'requirement': requirement,
  };
}

const List<Badge> allBadges = [
  Badge(
    id: 'badge_rising_star',
    name: 'Rising Star',
    description: 'Reach 100 Fame Score',
    icon: 'star',
    requirement: '100 Fame Score',
  ),
  Badge(
    id: 'badge_social_butterfly',
    name: 'Social Butterfly',
    description: 'Follow 10 people',
    icon: 'users',
    requirement: '10 Follows',
  ),
  Badge(
    id: 'badge_content_creator',
    name: 'Content Creator',
    description: 'Post 5 photos',
    icon: 'camera',
    requirement: '5 Posts',
  ),
  Badge(
    id: 'badge_trend_setter',
    name: 'Trend Setter',
    description: 'Complete 10 trending missions',
    icon: 'flame',
    requirement: '10 Missions',
  ),
  Badge(
    id: 'badge_fame_legend',
    name: 'Fame Legend',
    description: 'Reach 1000 Fame Score',
    icon: 'trophy',
    requirement: '1000 Fame Score',
  ),
  Badge(
    id: 'badge_comment_king',
    name: 'Conversation Starter',
    description: 'Leave 20 comments',
    icon: 'messageCircle',
    requirement: '20 Comments',
  ),
];
