import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/sourdough_starter_model.dart';
import 'recipe_list_page.dart';
import 'calculator_page.dart';
import 'sourdough_page.dart';

void main() {
  runApp(const SourdoughApp());
}

class SourdoughApp extends StatelessWidget {
  const SourdoughApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sauerteig-Assistent',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7A4A32),
          surface: const Color(0xFFFCFAF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1E7DF),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onNavigateToTab: (i) => setState(() => _selectedIndex = i)),
      const RecipeListPage(),
      const CalculatorPage(),
      const SourdoughPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE9D7CF),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Entdecken'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Rezepte'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), label: 'Rechner'),
          NavigationDestination(icon: Icon(Icons.bakery_dining_outlined), label: 'Sauerteig'),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final Function(int) onNavigateToTab;

  const HomePage({super.key, required this.onNavigateToTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  List<SourdoughStarter> starters = [];
  bool loading = true;

  static const String _defaultBreadImage =
      'assets/Bilder_Startseite/Bild1.jpg';

  @override
  void initState() {
    super.initState();
    _loadStarters();
  }

  Future<void> _loadStarters() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('sourdough_starters');

    if (data != null) {
      final decoded = json.decode(data) as List;
      setState(() {
        starters =
            decoded.map((e) => SourdoughStarter.fromJson(e)).toList();
        loading = false;
      });
    } else {
      setState(() => loading = false);
    }
  }

  // ---------- Greeting ----------

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) return "Guten Morgen ☀️";
    if (hour >= 11 && hour < 17) return "Hallo 👋";
    if (hour >= 17 && hour < 22) return "Guten Abend 🌙";
    return "Noch wach? 🌙";
  }

  String _getSubGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) return "Zeit für frisches Brot.";
    if (hour >= 11 && hour < 17) return "Was backen wir heute?";
    if (hour >= 17 && hour < 22) return "Perfekte Zeit für Sauerteig.";
    return "Dein Starter schläft wahrscheinlich schon.";
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroSection(context),
                  const SizedBox(height: 24),
                  _buildStarterStatusCard(),
                  const SizedBox(height: 24),
                  _buildStarterMood(),
                  const SizedBox(height: 24),
                  _buildRecipeInspiration(),
                  const SizedBox(height: 24),
                  _buildQuickActions(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  // ---------- Hero ----------

  Widget _buildHeroSection(BuildContext context) {
    final heroHeight = MediaQuery.of(context).size.height * 0.3;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: SizedBox(
        height: heroHeight,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              child: Image.asset(
                _defaultBreadImage,
                height: heroHeight,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.65),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        _getGreeting(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getSubGreeting(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ---------- Starter Status ----------

  Widget _buildStarterStatusCard() {
    if (starters.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Mein Starter heute", subtitle: "Lege deinen ersten Starter an"),
            const SizedBox(height: 12),
            _buildGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Noch kein Starter vorhanden",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Starte mit deinem ersten Sauerteig und behalte alle Fütterungen im Blick.",
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => widget.onNavigateToTab(3),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF7A4A32),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Starter erstellen"),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final starter = starters.first;
    final status = _getStatus(starter);
    final Color statusColor = status["color"] as Color;
    final primaryColor = const Color(0xFF7A4A32);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Mein Starter heute", subtitle: "Dein wichtigstes Projekt auf einen Blick"),
          const SizedBox(height: 12),
          _buildGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          starter.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          starter.type,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(status["emoji"] as String),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  status["text"] as String,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: 1 - _getHungerLevel(starter),
                  color: statusColor,
                  backgroundColor: statusColor.withOpacity(0.15),
                ),
                const SizedBox(height: 8),
                Text("Nächste Fütterung: ${_timeUntilNextFeed(starter)}"),
                Text("Zuletzt gefüttert: ${_formatLastFed(starter.lastFed)}"),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => widget.onNavigateToTab(3),
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Jetzt füttern"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => widget.onNavigateToTab(2),
                        child: const Text("Teig planen"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Starter List ----------

  Widget _buildStarterMood() {
    if (starters.length <= 1) return const SizedBox.shrink();

    final others = starters.skip(1).toList();

    return SizedBox(
      height: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildSectionTitle(
              "Starter entdecken",
              subtitle: "Wechsle schnell zwischen deinen Kulturen",
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: others.length,
              itemBuilder: (context, index) {
                final starter = others[index];
                final status = _getStatus(starter);
                final Color statusColor = status["color"] as Color;

                return Container(
                  width: 230,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              starter.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(status["emoji"] as String),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        starter.type,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Zuletzt gefüttert: ${_formatLastFed(starter.lastFed)}",
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const Spacer(),
                      LinearProgressIndicator(
                        value: 1 - _getHungerLevel(starter),
                        color: statusColor,
                        backgroundColor: statusColor.withOpacity(0.15),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => widget.onNavigateToTab(3),
                        icon: const Icon(Icons.remove_red_eye_outlined),
                        label: const Text("Details"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Recipes ----------

  Widget _buildRecipeInspiration() {
    final inspirations = [
      {
        "title": "Rustikales Landbrot",
        "hydration": "75 % Hydration",
        "time": "24 h Zeitplan",
      },
      {
        "title": "Walnuss & Honig",
        "hydration": "78 % Hydration",
        "time": "18 h Zeitplan",
      },
      {
        "title": "Ciabatta Light",
        "hydration": "80 % Hydration",
        "time": "12 h Zeitplan",
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            "Heute backen",
            subtitle: "Ideen, die zu deinem Starter passen",
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: inspirations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final inspiration = inspirations[index];
                return Container(
                  width: 240,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inspiration["title"]!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        inspiration["hydration"]!,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      Text(
                        inspiration["time"]!,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        onPressed: () => widget.onNavigateToTab(1),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: const Text("Rezept öffnen"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Quick Actions ----------

  Widget _buildQuickActions(BuildContext context) {
    final List<Map<String, Object>> actions = [
      {
        "title": "Starter pflegen",
        "description": "Fütterung dokumentieren & Werte prüfen",
        "icon": Icons.bakery_dining_outlined,
        "tab": 3,
      },
      {
        "title": "Teig berechnen",
        "description": "Hydration und Mengen mit dem Rechner planen",
        "icon": Icons.calculate_outlined,
        "tab": 2,
      },
      {
        "title": "Rezepte stöbern",
        "description": "Neue Ideen für deinen nächsten Backtag",
        "icon": Icons.menu_book_outlined,
        "tab": 1,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Schnelle Aktionen", subtitle: "Spring direkt dorthin, wo du weitermachen möchtest"),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: actions
                .map((action) => _QuickActionCard(
                      title: action["title"] as String,
                      description: action["description"] as String,
                      icon: action["icon"] as IconData,
                      onTap: () => widget.onNavigateToTab(action["tab"] as int),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.black54),
          ),
        ]
      ],
    );
  }

  Widget _buildGlassCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(20)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: Colors.white.withOpacity(0.15),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
          ),
          child: child,
        ),
      ),
    );
  }

  String _formatLastFed(DateTime date) {
    final diff = DateTime.now().difference(date);

    if (diff.inDays >= 1) {
      final days = diff.inDays;
      return "vor $days Tag${days > 1 ? 'en' : ''}";
    }

    if (diff.inHours >= 1) {
      return "vor ${diff.inHours} h";
    }

    if (diff.inMinutes <= 0) return "gerade eben";

    return "vor ${diff.inMinutes} min";
  }

  // ---------- Logic ----------

  double _getHungerLevel(SourdoughStarter s) {
    final interval = s.fridgeMode
        ? const Duration(days: 6)
        : (s.temperature < 18
            ? const Duration(hours: 36)
            : (s.temperature < 22
                ? const Duration(hours: 24)
                : (s.temperature < 25
                    ? const Duration(hours: 16)
                    : const Duration(hours: 12))));

    final sinceFed = DateTime.now().difference(s.lastFed);

    return min(1.0, sinceFed.inSeconds / interval.inSeconds);
  }

  String _timeUntilNextFeed(SourdoughStarter s) {

    final interval = s.fridgeMode
        ? const Duration(days: 6)
        : (s.temperature < 18
            ? const Duration(hours: 36)
            : (s.temperature < 22
                ? const Duration(hours: 24)
                : (s.temperature < 25
                    ? const Duration(hours: 16)
                    : const Duration(hours: 12))));

    final next = s.lastFed.add(interval);
    final diff = next.difference(DateTime.now());

    if (diff.isNegative || diff.inMinutes <= 0) return "jetzt";

    if (diff.inHours >= 24) {
      final days = diff.inDays;
      return "$days Tag${days > 1 ? 'e' : ''}";
    }

    if (diff.inHours >= 1) return "${diff.inHours} h";

    return "${diff.inMinutes} min";
  }

  Map<String, dynamic> _getStatus(SourdoughStarter s) {

    final hunger = _getHungerLevel(s);

    if (hunger < 0.7) {
      return {
        "emoji": "🌱",
        "color": Colors.green,
        "text": "Starter ist aktiv"
      };
    }

    if (hunger < 1) {
      return {
        "emoji": "😋",
        "color": Colors.orange,
        "text": "Starter wird hungrig"
      };
    }

    return {
      "emoji": "🥶",
      "color": Colors.red,
      "text": "Starter braucht Futter"
    };
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double maxWidth = (MediaQuery.of(context).size.width - 64) / 2;
    final double cardWidth = maxWidth.clamp(160.0, 240.0);
    const accentColor = Color(0xFF7A4A32);

    return SizedBox(
      width: cardWidth,
      height: 200,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9D7CF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accentColor),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Los geht's",
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.arrow_outward, color: accentColor, size: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}