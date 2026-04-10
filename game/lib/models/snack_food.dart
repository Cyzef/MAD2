/// Represents a junk food snack that the snake can eat.
class SnackFood {
  final String emoji;
  final String name;
  final int points;

  const SnackFood({
    required this.emoji,
    required this.name,
    required this.points,
  });

  static const List<SnackFood> allSnacks = [
    SnackFood(emoji: '🍕', name: 'Pizza', points: 10),
    SnackFood(emoji: '🌮', name: 'Nachos', points: 15),
    SnackFood(emoji: '🍰', name: 'Cake', points: 20),
    SnackFood(emoji: '🍔', name: 'Burger', points: 10),
    SnackFood(emoji: '🍩', name: 'Donut', points: 15),
    SnackFood(emoji: '🍟', name: 'Fries', points: 10),
    SnackFood(emoji: '🌭', name: 'Hotdog', points: 10),
    SnackFood(emoji: '🧁', name: 'Cupcake', points: 20),
    SnackFood(emoji: '🍿', name: 'Popcorn', points: 15),
    SnackFood(emoji: '🥤', name: 'Soda', points: 5),
  ];
}
