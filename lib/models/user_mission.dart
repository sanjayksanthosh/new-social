class UserMission {
  final String missionId;
  int progress;
  final int requirement;
  bool completed;
  bool claimed;
  final int rewardPoints;

  UserMission({
    required this.missionId,
    this.progress = 0,
    required this.requirement,
    this.completed = false,
    this.claimed = false,
    this.rewardPoints = 0,
  });

  double get progressFraction => (progress / requirement).clamp(0.0, 1.0);

  factory UserMission.fromJson(Map<String, dynamic> json) {
    return UserMission(
      missionId: json['missionId'] as String,
      progress: json['progress'] as int? ?? 0,
      requirement: json['requirement'] as int,
      completed: json['completed'] as bool? ?? false,
      claimed: json['claimed'] as bool? ?? false,
      rewardPoints: json['rewardPoints'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'missionId': missionId,
    'progress': progress,
    'requirement': requirement,
    'completed': completed,
    'claimed': claimed,
    'rewardPoints': rewardPoints,
  };
}
