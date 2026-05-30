import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/daily_mission.dart';
import '../../models/user_mission.dart';

IconData _missionIcon(String name) {
  switch (name) {
    case 'heart': return LucideIcons.heart;
    case 'messageCircle': return LucideIcons.messageCircle;
    case 'camera': return LucideIcons.camera;
    case 'userPlus': return LucideIcons.userPlus;
    case 'trendingUp': return LucideIcons.trendingUp;
    case 'flame': return LucideIcons.flame;
    case 'zap': return LucideIcons.zap;
    default: return LucideIcons.zap;
  }
}

class MissionCard extends StatelessWidget {
  final DailyMission mission;
  final UserMission userMission;
  final VoidCallback? onClaim;

  const MissionCard({
    super.key,
    required this.mission,
    required this.userMission,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = userMission.completed;
    final isClaimed = userMission.claimed;
    final progress = userMission.progressFraction;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isComplete && !isClaimed
              ? Colors.amber.withValues(alpha: 0.5)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: mission.trendRelated
                  ? Colors.orange.withValues(alpha: 0.1)
                  : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _missionIcon(mission.iconAsset),
              size: 22,
              color: mission.trendRelated ? Colors.orange : Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        mission.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (mission.trendRelated)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'TREND',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.orange[700],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  mission.description,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
                if (mission.trendTopic != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      mission.trendTopic!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange[600],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: Colors.grey.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation(
                            isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${userMission.progress}/${mission.requirement}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (isComplete && !isClaimed)
            GestureDetector(
              onTap: onClaim,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.gift, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      '+${mission.rewardPoints}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (isClaimed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.check, size: 18, color: Colors.green[600]),
            ),
        ],
      ),
    );
  }
}
