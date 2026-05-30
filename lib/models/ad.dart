class Ad {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String ctaText;
  final String advertiser;
  final String? advertiserAvatar;
  final AdType type;

  Ad({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.ctaText,
    required this.advertiser,
    this.advertiserAvatar,
    this.type = AdType.card,
  });
}

enum AdType {
  card, // Standalone card ad
  sponsored, // Looks like a regular post with "Sponsored" tag
  overlay, // Small banner overlay on a post
}
