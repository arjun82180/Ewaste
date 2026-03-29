class Badge {
  final String title;
  final String emoji;
  final int pointsRequired;

  const Badge({
    required this.title,
    required this.emoji,
    required this.pointsRequired,
  });
}

const List<Badge> badges = [
  Badge(title: "Green Beginner", emoji: "🌱", pointsRequired: 0),
  Badge(title: "Green Supporter", emoji: "🍀", pointsRequired: 1000),
  Badge(title: "Eco Saver", emoji: "🌿", pointsRequired: 2000),
  Badge(title: "Green Hero", emoji: "🌍", pointsRequired: 3000),
  Badge(title: "Planet Protector", emoji: "🌎", pointsRequired: 4000),
  Badge(title: "Earth Guardian", emoji: "🌳", pointsRequired: 5000),
  Badge(title: "Eco Champion", emoji: "🏆", pointsRequired: 6000),
];
