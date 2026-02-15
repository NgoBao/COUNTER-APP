import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() {
  runApp(const MyApp());
}

/// App root: holds ThemeMode state
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;

  // initial set color theme
  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }

  @override
  Widget build(BuildContext context) {
    //CUSTOMIZE FOR THE lIGHT MODE
    final light = ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF7F7FB),
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange), // background-color
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFC107),  // background-color
        foregroundColor: Colors.black,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );

    // CUSTOMIZE FOR THE DARK MODE
    final dark = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B1020), // navbar background-color
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple, // background-color
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B1B3A),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CW1 Counter & Toggle',
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: light,
      darkTheme: dark,
      home: MyHomePage(
        title: 'CW1 Counter & Toggle Image Mode',
        toggleTheme: _toggleTheme,
        isDark: _isDark,
      ),
    );
  }
}

// MAIN PAGE
class MyHomePage extends StatefulWidget {
  final String title;
  final VoidCallback toggleTheme;
  final bool isDark;

  const MyHomePage({
    super.key,
    required this.title,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {

  int _counter = 0;
  bool _isFirstImage = true;

  // NEW: history list (max 5)
  final List<int> _history = [];

  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );

    _anim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.value = 1.0;

    _loadCounter(); // NEW: restore saved counter
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------
  //   PERSISTENCE
  // ---------------------------
  Future<void> _loadCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = prefs.getInt('counter') ?? 0;
    });
  }

  Future<void> _saveCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('counter', _counter);
  }

  // ---------------------------
  //   HISTORY (last 5 actions)
  // ---------------------------
  void _pushHistory() {
    _history.add(_counter);
    if (_history.length > 5) {
      _history.removeAt(0);
    }
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _counter = _history.removeLast();
    });
    _saveCounter();
  }

  // ---------------------------
  //   COUNTER ACTIONS
  // ---------------------------
  void _add(int step) {
    setState(() {
      _pushHistory();
      _counter += step;
    });
    _saveCounter();
  }

  void _decrement() {
    if (_counter == 0) return;
    setState(() {
      _pushHistory();
      _counter--;
    });
    _saveCounter();
  }

  void _reset() {
    if (_counter == 0) return;
    setState(() {
      _pushHistory();
      _counter = 0;
    });
    _saveCounter();
  }

  // ---------------------------
  //   IMAGE + THEME TOGGLE
  // ---------------------------
  void _toggleImageAndTheme() {
    _controller.reverse().then((_) {
      if (!mounted) return;

      setState(() {
        _isFirstImage = !_isFirstImage;
      });

      widget.toggleTheme();

      _controller.forward();
    });
  }

  Color _counterColor() {
    if (_counter < 10) return Colors.green;
    if (_counter < 20) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Switch to Light' : 'Switch to Dark',
            onPressed: widget.toggleTheme,
            icon: Icon(widget.isDark ? Icons.dark_mode : Icons.light_mode),
          ),
        ],
      ),

      // NEW: Undo button
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20, right: 10),
        child: FloatingActionButton(
    onPressed: _history.isNotEmpty ? _undo : null,
    child: const Icon(Icons.undo),
  ),
),


      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Counter',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              Text(
                '$_counter',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                  color: _counterColor(),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => _add(1),
                    child: const Text('+1'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _add(5),
                    child: const Text('+5'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _add(10),
                    child: const Text('+10'),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _counter > 0 ? _decrement : null,
                    child: const Text('Decrement'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _counter > 0 ? _reset : null,
                    child: const Text('Reset'),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                'Tap the image to toggle Sun/Moon + Theme',
                style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
              ),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: _toggleImageAndTheme,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: cs.surface.withOpacity(widget.isDark ? 0.25 : 0.9),
                    boxShadow: [
                      BoxShadow(
                        color: (_isFirstImage
                                ? Colors.orangeAccent
                                : Colors.blueAccent)
                            .withOpacity(widget.isDark ? 0.35 : 0.25),
                        blurRadius: 30,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: FadeTransition(
                    opacity: _anim,
                    child: ScaleTransition(
                      scale: _anim,
                      child: Image.asset(
                        _isFirstImage ? 'assets/sun.png' : 'assets/moon.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: _toggleImageAndTheme,
                child: const Text('Toggle Image + Theme'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
