String getBadge(int points) {
  if (points >= 6000) return "🏆 Eco Champion";
  if (points >= 5000) return "🌳 Earth Guardian";
  if (points >= 4000) return "🌎 Planet Protector";
  if (points >= 3000) return "🌍 Green Hero";
  if (points >= 2000) return "🌿 Eco Saver";
  if (points >= 1000) return "🍀 Green Supporter";
  return "🌱 Green Beginner";
}
