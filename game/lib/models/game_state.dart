import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'snack_food.dart';

enum Direction { up, down, left, right }

enum GameStatus { ready, playing, paused, gameOver }

class GameState {
  static const int rows = 20;
  static const int columns = 20;

  List<Point<int>> snake = [];
  Point<int> food = const Point(10, 10);
  SnackFood currentSnack = SnackFood.allSnacks[0];
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  GameStatus status = GameStatus.ready;
  int score = 0;
  int highScore = 0;
  String username;
  final Random _random = Random();

  GameState({required this.username}) {
    _initSnake();
    _spawnFood();
    loadHighScore();
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('highscore_$username') ?? 0;
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highscore_$username', highScore);
  }

  void _initSnake() {
    snake = [
      const Point(5, 10),
      const Point(4, 10),
      const Point(3, 10),
    ];
    direction = Direction.right;
    nextDirection = Direction.right;
  }

  void reset() {
    _initSnake();
    score = 0;
    status = GameStatus.ready;
    _spawnFood();
  }

  void _spawnFood() {
    Point<int> newFood;
    do {
      newFood = Point(
        _random.nextInt(columns),
        _random.nextInt(rows),
      );
    } while (snake.contains(newFood));
    food = newFood;
    currentSnack =
        SnackFood.allSnacks[_random.nextInt(SnackFood.allSnacks.length)];
  }

  void setDirection(Direction newDir) {
    if ((direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up) ||
        (direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left)) {
      return;
    }
    nextDirection = newDir;
  }

  bool tick() {
    if (status != GameStatus.playing) return true;

    direction = nextDirection;

    final head = snake.first;
    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
    }

    // Check wall collision
    if (newHead.x < 0 ||
        newHead.x >= columns ||
        newHead.y < 0 ||
        newHead.y >= rows) {
      status = GameStatus.gameOver;
      if (score > highScore) {
        highScore = score;
        _saveHighScore();
      }
      return false;
    }

    // Check self collision
    if (snake.contains(newHead)) {
      status = GameStatus.gameOver;
      if (score > highScore) {
        highScore = score;
        _saveHighScore();
      }
      return false;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      score += currentSnack.points;
      _spawnFood();
    } else {
      snake.removeLast();
    }

    return true;
  }

  int get tickMs {
    final base = 200;
    final speedUp = (score ~/ 50) * 15;
    return (base - speedUp).clamp(80, 200);
  }
}
