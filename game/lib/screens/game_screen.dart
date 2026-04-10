import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_state.dart';
import 'login_screen.dart';

class GameScreen extends StatefulWidget {
  final String username;
  const GameScreen({super.key, required this.username});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _game;
  Timer? _timer;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _game = GameState(username: widget.username);
    // Load high score async then refresh UI
    _game.loadHighScore().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _game.reset();
    _game.status = GameStatus.playing;
    _startTimer();
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: _game.tickMs), (_) {
      final alive = _game.tick();
      if (!alive) {
        _timer?.cancel();
        HapticFeedback.heavyImpact();
      } else {
        if (_timer!.tick % 5 == 0) {
          _startTimer();
        }
      }
      setState(() {});
    });
  }

  void _onSwipe(Direction dir) {
    if (_game.status == GameStatus.ready) {
      _game.status = GameStatus.playing;
      _game.setDirection(dir);
      _startTimer();
      setState(() {});
    } else if (_game.status == GameStatus.playing) {
      _game.setDirection(dir);
    }
  }

  void _logout() {
    _timer?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF4CAF50)),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(
          'SNAK 🐍',
          style: TextStyle(
            color: Color(0xFF4CAF50),
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        actions: [
          _scoreChip('🏆', '${_game.highScore}'),
          const SizedBox(width: 8),
          _scoreChip('⭐', '${_game.score}'),
          const SizedBox(width: 12),
        ],
      ),
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(child: _buildGameArea()),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1A1A2E),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFF1A1A2E),
                  child: Text('🐍', style: TextStyle(fontSize: 30)),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Snack Hunter',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.play_arrow, 'New Game', () {
            Navigator.pop(context);
            _startGame();
          }),
          _drawerItem(Icons.emoji_events, 'High Score', () {
            Navigator.pop(context);
            _showHighScoreDialog();
          }),
          _drawerItem(Icons.info_outline, 'How to Play', () {
            Navigator.pop(context);
            _showHowToPlayDialog();
          }),
          _drawerItem(Icons.fastfood, 'Snack Menu', () {
            Navigator.pop(context);
            _showSnackMenuDialog();
          }),
          const Divider(color: Colors.white12),
          _drawerItem(Icons.code, 'About', () {
            Navigator.pop(context);
            _showAboutDialog();
          }),
          _drawerItem(Icons.logout, 'Logout', _logout),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4CAF50)),
      title: Text(title, style: const TextStyle(color: Colors.white70)),
      onTap: onTap,
    );
  }

  void _showHighScoreDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Row(
          children: [
            Text('🏆 ', style: TextStyle(fontSize: 24)),
            Text('High Score', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_game.highScore}',
              style: const TextStyle(
                color: Color(0xFF4CAF50),
                fontSize: 48,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Player: ${widget.username}',
              style: const TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 4),
            const Text(
              'Saved locally on this device',
              style: TextStyle(color: Colors.white30, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('NICE!', style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }

  void _showHowToPlayDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('🎮 How to Play',
            style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Swipe or use D-pad to move',
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 6),
            Text('• Eat junk food snacks to grow',
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 6),
            Text('• Different snacks = different points',
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 6),
            Text("• Don't hit the walls or yourself!",
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 6),
            Text('• Speed increases as you score more',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('GOT IT!',
                style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }

  void _showSnackMenuDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('🍕 Snack Menu',
            style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final snack in _snackList())
                ListTile(
                  dense: true,
                  leading: Text(snack.$1, style: const TextStyle(fontSize: 24)),
                  title: Text(snack.$2,
                      style: const TextStyle(color: Colors.white70)),
                  trailing: Text(
                    '+${snack.$3}',
                    style: const TextStyle(
                      color: Color(0xFF4CAF50),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('YUM!',
                style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }

  List<(String, String, int)> _snackList() {
    return const [
      ('🍕', 'Pizza', 10),
      ('🌮', 'Nachos', 15),
      ('🍰', 'Cake', 20),
      ('🍔', 'Burger', 10),
      ('🍩', 'Donut', 15),
      ('🍟', 'Fries', 10),
      ('🌭', 'Hotdog', 10),
      ('🧁', 'Cupcake', 20),
      ('🍿', 'Popcorn', 15),
      ('🥤', 'Soda', 5),
    ];
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title:
            const Text('About Snak', style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SNAK v1.0',
                style: TextStyle(
                    color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('A snake game where you munch on junk food snacks!',
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 12),
            Text('Built with Flutter',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            Text('MAD Lab - Experiment 12',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            Text('6AIDS-24',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('COOL!',
                style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text(
            _game.status == GameStatus.ready
                ? 'Swipe to start!'
                : _game.status == GameStatus.gameOver
                    ? 'Game Over!'
                    : 'Munch munch...',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const Spacer(),
          Text(
            'Player: ${widget.username}',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _scoreChip(String icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gridSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        final cellSize = gridSize / GameState.columns;

        return GestureDetector(
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity == null) return;
            if (details.primaryVelocity! < 0) {
              _onSwipe(Direction.up);
            } else {
              _onSwipe(Direction.down);
            }
          },
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity == null) return;
            if (details.primaryVelocity! < 0) {
              _onSwipe(Direction.left);
            } else {
              _onSwipe(Direction.right);
            }
          },
          child: Center(
            child: Stack(
              children: [
                Container(
                  width: gridSize,
                  height: gridSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _GridPainter(cellSize),
                    child: Stack(
                      children: [
                        Positioned(
                          left: _game.food.x * cellSize,
                          top: _game.food.y * cellSize,
                          child: SizedBox(
                            width: cellSize,
                            height: cellSize,
                            child: Center(
                              child: Text(
                                _game.currentSnack.emoji,
                                style: TextStyle(fontSize: cellSize * 0.7),
                              ),
                            ),
                          ),
                        ),
                        ..._buildSnake(cellSize),
                      ],
                    ),
                  ),
                ),
                if (_game.status == GameStatus.gameOver)
                  Container(
                    width: gridSize,
                    height: gridSize,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('💀', style: TextStyle(fontSize: 60)),
                        const SizedBox(height: 12),
                        const Text(
                          'GAME OVER',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Score: ${_game.score}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 20),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _startGame,
                          icon: const Icon(Icons.refresh),
                          label: const Text(
                            'PLAY AGAIN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_game.status == GameStatus.ready)
                  GestureDetector(
                    onTap: _startGame,
                    child: Container(
                      width: gridSize,
                      height: gridSize,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🐍', style: TextStyle(fontSize: 50)),
                          SizedBox(height: 16),
                          Text(
                            'TAP TO START',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Swipe to move, eat all the snacks!',
                            style:
                                TextStyle(color: Colors.white38, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSnake(double cellSize) {
    return List.generate(_game.snake.length, (i) {
      final segment = _game.snake[i];
      final isHead = i == 0;
      final progress = i / _game.snake.length;

      final color = Color.lerp(
        const Color(0xFF4CAF50),
        const Color(0xFF1B5E20),
        progress,
      )!;

      return Positioned(
        left: segment.x * cellSize + 1,
        top: segment.y * cellSize + 1,
        child: Container(
          width: cellSize - 2,
          height: cellSize - 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(isHead ? 6 : 4),
            boxShadow: isHead
                ? [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.5),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: isHead
              ? Center(
                  child: Text(
                    '😋',
                    style: TextStyle(fontSize: cellSize * 0.55),
                  ),
                )
              : null,
        ),
      );
    });
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_game.currentSnack.emoji,
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  'Next: ${_game.currentSnack.name} (+${_game.currentSnack.points})',
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            width: 160,
            child: Column(
              children: [
                _dpadButton(Icons.arrow_drop_up, Direction.up),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _dpadButton(Icons.arrow_left, Direction.left),
                    const SizedBox(width: 48, height: 48),
                    _dpadButton(Icons.arrow_right, Direction.right),
                  ],
                ),
                _dpadButton(Icons.arrow_drop_down, Direction.down),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dpadButton(IconData icon, Direction dir) {
    return GestureDetector(
      onTap: () => _onSwipe(dir),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white54, size: 32),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final double cellSize;
  _GridPainter(this.cellSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 0.5;

    for (var i = 0; i <= GameState.columns; i++) {
      final x = i * cellSize;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var i = 0; i <= GameState.rows; i++) {
      final y = i * cellSize;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
