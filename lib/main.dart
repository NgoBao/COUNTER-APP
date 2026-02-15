import 'package:flutter/material.dart';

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

// STATE CHANGE - ANIMATION
class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  int _counter = 0;
  bool _isFirstImage = true;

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

    // INITIAL SET FOR OPACITY
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // THREE MAIN FUNCTIONS 
  void _add(int step) { // CUSTOMIZE WITH SPECIFIC INCREMENT
    setState(() => _counter += step);
  }

  void _decrement() {
    if (_counter == 0) return;
    setState(() => _counter--);
  }

  void _reset() {
    if (_counter == 0) return;
    setState(() => _counter = 0);
  }

  // SWITCH IAMGE ALONG WITH THEMES
  void _toggleImageAndTheme() {
    _controller.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _isFirstImage = !_isFirstImage;
      });

      // ATTACH THE THEME TO THE FUNCTION CALL TO MAKE SWITCHING SAME TIME
      widget.toggleTheme();

      _controller.forward();
    });
  }

  // MAKE IT LITTLE MORE FUN FOR NUMBERS INCREASED, DECREASED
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
          // TOGGLE BUTTON ANIMATION
          IconButton(
            tooltip: widget.isDark ? 'Switch to Light' : 'Switch to Dark',
            onPressed: widget.toggleTheme,
            icon: Icon(widget.isDark ? Icons.dark_mode : Icons.light_mode),
          ),
        ],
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
                    child: const Text('+1'), // INCREASEMENT SETTINGS
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _add(5),
                    child: const Text('+5'), // INCREASEMENT SETTINGS
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _add(10),
                    child: const Text('+10'), // INCREASEMENT SETTINGS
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
                style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7  )),
              ),

              const SizedBox(height: 12),
              // WRAP THE IMAGE WITH GESTURE DETECTOR TO MAKE IT CLICKABLE, THEN ANIMATE WITH FADE AND SCALE TRANSITION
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
