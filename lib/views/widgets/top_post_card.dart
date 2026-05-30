import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/post.dart';

class TopPostCard extends StatelessWidget {
  final Post post;
  final int rank;

  const TopPostCard({super.key, required this.post, required this.rank});

  @override
  Widget build(BuildContext context) {
    final score = post.fameScore > 0 ? post.fameScore : post.computedFameScore;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area
          SizedBox(
            height: 180,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: post.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(LucideIcons.image, size: 40, color: Colors.grey),
                  ),
                ),
                // Gradient overlay at bottom for readability
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
                      ),
                    ),
                  ),
                ),
                // Rank badge top-left
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rank == 1
                          ? Colors.amber
                          : rank == 2
                              ? Colors.grey[350]
                              : rank == 3
                                  ? Colors.brown[300]
                                  : Colors.black.withValues(alpha: 0.6),
                    ),
                    child: Center(
                      child: rank <= 3
                          ? Icon(
                              rank == 1
                                  ? LucideIcons.trophy
                                  : rank == 2
                                      ? LucideIcons.medal
                                      : LucideIcons.award,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '$rank',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                ),
                // Fame score badge bottom-right
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.star, size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Info section
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: post.user.profileImageUrl.isNotEmpty
                      ? CachedNetworkImageProvider(post.user.profileImageUrl)
                      : null,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: post.user.profileImageUrl.isEmpty
                      ? Icon(LucideIcons.user, size: 14, color: Theme.of(context).colorScheme.primary)
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.user.username,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        post.caption,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.heart, size: 13, color: Colors.red[400]),
                const SizedBox(width: 4),
                Text(
                  '${post.likesCount}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                ),
                const SizedBox(width: 12),
                Icon(LucideIcons.messageCircle, size: 13, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  '${post.commentsCount}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
