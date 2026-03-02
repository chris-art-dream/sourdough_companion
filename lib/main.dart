
import 'package:flutter/material.dart';

import 'dart:convert';

import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

// Deine Model-Imports (Achte darauf, dass die Pfade stimmen!)

import 'models/sourdough_starter_model.dart';

import 'recipe_list_page.dart';

import 'calculator_page.dart';

import 'sourdough_page.dart';



class MainNavigation extends StatefulWidget {

  const MainNavigation({super.key});



  @override

  State<MainNavigation> createState() => _MainNavigationState();

}



class _MainNavigationState extends State<MainNavigation> {

  int _selectedIndex = 0;



  @override

  Widget build(BuildContext context) {

    final List<Widget> pages = [

      HomePage(onNavigateToTab: (index) => setState(() => _selectedIndex = index)),

      const RecipeListPage(),

      const CalculatorPage(),

      const SourdoughPage(),

    ];

    return Scaffold(

      body: IndexedStack(index: _selectedIndex, children: pages),

      bottomNavigationBar: NavigationBar(

        selectedIndex: _selectedIndex,

        onDestinationSelected: (index) => setState(() => _selectedIndex = index),

        backgroundColor: Colors.white,

        indicatorColor: const Color(0xFF7A4A32).withAlpha(30),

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

        appBarTheme: const AppBarTheme(

          backgroundColor: Color(0xFFFCFAF8),

          foregroundColor: Color(0xFF2D1B14),

          elevation: 0,

        ),

      ),

      home: const MainNavigation(),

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

  static const String _defaultBreadImage = 'assets/Bilder_Startseite/Bild1.jpg';



  @override

  void initState() {

    super.initState();

    _loadStarters();

  }



  Future<void> _loadStarters() async {

    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString('sourdough_starters');

    if (data != null) {

      try {

        final List<dynamic> decoded = json.decode(data);

        setState(() {

          starters = decoded.map((e) => SourdoughStarter.fromJson(e)).toList();

          loading = false;

        });

      } catch (e) {

        setState(() => loading = false);

      }

    } else {

      setState(() => loading = false);

    }

  }



  String _getGreeting() {

    final hour = DateTime.now().hour;

    if (hour < 11) return "Guten Morgen";

    if (hour < 18) return "Guten Tag";

    return "Guten Abend";

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        width: double.infinity,

        height: double.infinity,

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,

            colors: [Color(0xFFF7E9D7), Color(0xFFE8D8CF), Color(0xFFFCFAF8)],

          ),

        ),

        child: SafeArea(

          child: loading

              ? const Center(child: CircularProgressIndicator())

              : RefreshIndicator(

                  onRefresh: _loadStarters,

                  child: SingleChildScrollView(

                    physics: const AlwaysScrollableScrollPhysics(),

                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [

                        _buildHeroSection(context),

                        const SizedBox(height: 24),

                        _buildDayBoard(),

                        const SizedBox(height: 24),

                        _buildStarterMood(),

                        const SizedBox(height: 24),

                        _buildRecipeInspiration(),

                        const SizedBox(height: 24),

                        _buildWeeklyGoal(),

                        const SizedBox(height: 16),

                        _buildChallengeCard(),

                        const SizedBox(height: 24),

                        _buildMoodboard(),

                        const SizedBox(height: 32),

                      ],

                    ),

                  ),

                ),

        ),

      ),

    );

  }

                      // ...existing code...



  Widget _buildHeroImage() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

      child: ClipRRect(

        borderRadius: BorderRadius.circular(24),

        child: Image.asset(

          'assets/Bilder_Startseite/Bild1.jpg',

          height: 180,

          width: double.infinity,

          fit: BoxFit.cover,

        ),

      ),

    );

  }



  Widget _buildHeroSection(BuildContext context) {

    return Stack(

      children: [

        ClipRRect(

          borderRadius: const BorderRadius.only(

            bottomLeft: Radius.circular(32),

            bottomRight: Radius.circular(32),

          ),

          child: Image.asset(

            _defaultBreadImage,

            height: MediaQuery.of(context).size.height * 0.35,

            width: MediaQuery.of(context).size.width,

            fit: BoxFit.cover,

          ),

        ),

        Positioned(

          left: 28,

          right: 28,

          top: 40,

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(

                "${_getGreeting()}, Chris",

                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),

              ),

              const SizedBox(height: 6),

              const Text(

                "Heute wird dein Sauerteig zum Highlight.",

                style: TextStyle(fontSize: 16, color: Colors.white70),

              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(

                onPressed: () => widget.onNavigateToTab(3),

                style: ElevatedButton.styleFrom(

                  backgroundColor: Colors.white,

                  foregroundColor: const Color(0xFF7A4A32),

                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),

                ),

                icon: const Icon(Icons.play_arrow_rounded),

                label: const Text("Neues Brot planen"),

              ),

            ],

          ),

        ),

      ],

    );

  }



  Widget _buildDayBoard() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Column(

        children: [

          Container(

            width: double.infinity,

            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(

              borderRadius: BorderRadius.circular(28),

              gradient: const LinearGradient(

                colors: [Color(0xFFFFE1C4), Color(0xFFF6C29F)],

              ),

              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],

            ),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: const [

                Text("Tagesstimmung", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7A4A32))),

                SizedBox(height: 6),

                Text("Perfekte Temperatur zum Füttern. Dein Starter liebt es heute!", style: TextStyle(fontSize: 14)),

              ],

            ),

          ),

          const SizedBox(height: 16),

          Row(

            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [

              _timelinePill("Letzte Fütterung", starters.isEmpty ? "-" : _formatDateTime(starters.first.lastFed)),

              _timelinePill("Nächster Feed", starters.isEmpty ? "-" : _timeUntilNextFeed(starters.first)),

              _timelinePill("Backtag", "Samstag"),

            ],

          ),

        ],

      ),

    );

  }



  Widget _timelinePill(String label, String value) {

    return Container(

      width: 110,

      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3))],

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),

          const SizedBox(height: 6),

          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),

        ],

      ),

    );

  }



  Widget _buildStarterMood() {

    if (starters.isEmpty) {

      return Padding(

        padding: const EdgeInsets.symmetric(horizontal: 20),

        child: Container(

          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(

            color: Colors.white,

            borderRadius: BorderRadius.circular(28),

            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12)],

          ),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: const [

              Text("Noch kein Starter", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

              SizedBox(height: 8),

              Text("Lege jetzt los und erstell deinen ersten Sauerteig im Tab unten."),

            ],

          ),

        ),

      );

    }

    return SizedBox(

      height: 160,

      child: ListView.separated(

        padding: const EdgeInsets.symmetric(horizontal: 20),

        scrollDirection: Axis.horizontal,

        itemCount: starters.length,

        separatorBuilder: (_, __) => const SizedBox(width: 16),

        itemBuilder: (context, index) {

          final starter = starters[index];

          final status = _getStatus(starter);

          return Container(

            width: 220,

            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius: BorderRadius.circular(24),

              boxShadow: [BoxShadow(color: (status['color'] as Color).withOpacity(0.15), blurRadius: 14, offset: const Offset(0, 6))],

            ),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Row(

                  children: [

                    Text(starter.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

                    const Spacer(),

                    Text(status['emoji'] as String),

                  ],

                ),

                const SizedBox(height: 6),

                Text(status['text'] as String, style: TextStyle(color: status['color'] as Color)),

                const Spacer(),

                LinearProgressIndicator(

                  value: 1 - _getHungerLevel(starter),

                  backgroundColor: Colors.grey.shade200,

                  color: status['color'] as Color,

                ),

                const SizedBox(height: 6),

                Text("Nächste Fütterung: ${_timeUntilNextFeed(starter)}", style: const TextStyle(fontSize: 12, color: Colors.black54)),

              ],

            ),

          );

        },

      ),

    );

  }



  Widget _buildRecipeInspiration() {

    final inspirations = [

      {"title": "Rustikales Landbrot", "tag": "Klassiker", "image": _defaultBreadImage},

      {"title": "Walnuss & Honig", "tag": "Neu", "image": _defaultBreadImage},

      {"title": "Ciabatta Light", "tag": "Schnell", "image": _defaultBreadImage},

    ];

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        const Padding(

          padding: EdgeInsets.symmetric(horizontal: 20),

          child: Text("Heute probieren", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

        ),

        const SizedBox(height: 12),

        SizedBox(

          height: 150,

          child: ListView.separated(

            scrollDirection: Axis.horizontal,

            padding: const EdgeInsets.symmetric(horizontal: 20),

            itemCount: inspirations.length,

            separatorBuilder: (_, __) => const SizedBox(width: 16),

            itemBuilder: (context, index) {

              final item = inspirations[index];

              return SizedBox(

                width: 220,

                child: ClipRRect(

                  borderRadius: BorderRadius.circular(24),

                  child: Stack(

                    children: [

                      Positioned.fill(

                        child: Image.asset(

                          item['image'] as String,

                          fit: BoxFit.cover,

                        ),

                      ),

                      Positioned.fill(

                        child: Container(

                          decoration: BoxDecoration(

                            gradient: LinearGradient(

                              begin: Alignment.topCenter,

                              end: Alignment.bottomCenter,

                              colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.6)],

                            ),

                          ),

                        ),

                      ),

                      Positioned.fill(

                        child: Padding(

                          padding: const EdgeInsets.all(18),

                          child: Column(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              Container(

                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

                                decoration: BoxDecoration(

                                  color: Colors.white.withOpacity(0.85),

                                  borderRadius: BorderRadius.circular(20),

                                ),

                                child: Text(

                                  item['tag'] as String,

                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),

                                ),

                              ),

                              const Spacer(),

                              Text(

                                item['title'] as String,

                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),

                              ),

                              const SizedBox(height: 4),

                              const Text("Inspiration ansehen", style: TextStyle(fontSize: 12, color: Colors.white70)),

                            ],

                          ),

                        ),

                      ),

                    ],

                  ),

                ),

              );

            },

          ),

        ),

      ],

    );

  }



  Widget _buildWeeklyGoal() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Container(

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius: BorderRadius.circular(28),

          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12)],

        ),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text("Wochenziel", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            const SizedBox(height: 6),

            const Text("2 von 3 Backtagen geschafft"),

            const SizedBox(height: 12),

            ClipRRect(

              borderRadius: BorderRadius.circular(12),

              child: LinearProgressIndicator(

                value: 2 / 3,

                minHeight: 10,

                color: const Color(0xFF7A4A32),

                backgroundColor: Colors.grey.shade200,

              ),

            ),

          ],

        ),

      ),

    );

  }



  Widget _buildChallengeCard() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Container(

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(

          gradient: const LinearGradient(colors: [Color(0xFF7A4A32), Color(0xFFB0745C)]),

          borderRadius: BorderRadius.circular(28),

          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 4))],

        ),

        child: Row(

          children: [

            Expanded(

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: const [

                  Text("Micro-Challenge", style: TextStyle(color: Colors.white70)),

                  SizedBox(height: 8),

                  Text("Backe heute ein Brot mit Körner-Crunch", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),

                ],

              ),

            ),

            IconButton(

              onPressed: () {},

              icon: const Icon(Icons.rocket_launch, color: Colors.white),

            ),

          ],

        ),

      ),

    );

  }



  Widget _buildMoodboard() {

    final moods = [

      {"title": "Mehlkunst", "image": _defaultBreadImage},

      {"title": "Handwerk", "image": _defaultBreadImage},

      {"title": "Community", "image": _defaultBreadImage},

    ];

    return SizedBox(

      height: 140,

      child: ListView.separated(

        scrollDirection: Axis.horizontal,

        padding: const EdgeInsets.symmetric(horizontal: 20),

        itemCount: moods.length,

        separatorBuilder: (_, __) => const SizedBox(width: 16),

        itemBuilder: (context, index) {

          final mood = moods[index];

          return SizedBox(

            width: 160,

            child: ClipRRect(

              borderRadius: BorderRadius.circular(24),

              child: Stack(

                children: [

                  Positioned.fill(

                    child: Image.asset(

                      mood['image'] as String,

                      fit: BoxFit.cover,

                      color: Colors.black.withOpacity(0.15),

                      colorBlendMode: BlendMode.darken,

                    ),

                  ),

                  Positioned.fill(

                    child: Container(

                      padding: const EdgeInsets.all(16),

                      alignment: Alignment.bottomLeft,

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        mainAxisAlignment: MainAxisAlignment.end,

                        children: [

                          Text(

                            mood['title'] as String,

                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),

                          ),

                          const Text("Mood", style: TextStyle(color: Colors.white70)),

                        ],

                      ),

                    ),

                  ),

                ],

              ),

            ),

          );

        },

      ),

    );

  }



  Widget _buildHeader() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text("Hallo Bäcker!", style: TextStyle(color: Colors.brown.shade300, fontSize: 16)),

              const Text("Dein Dashboard", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),

            ],

          ),

          const CircleAvatar(

            radius: 25,

            backgroundColor: Color(0xFF7A4A32),

            child: Icon(Icons.person, color: Colors.white),

          )

        ],

      ),

    );

  }



  // ...existing code...



  Widget _buildJarIcon(double hunger, Color color, String emoji) {

    return Stack(

      alignment: Alignment.bottomCenter,

      children: [

        Container(

          width: 36, height: 48,

          decoration: BoxDecoration(

            color: const Color(0xFFEDE7DE),

            borderRadius: BorderRadius.circular(10),

            border: Border.all(color: color, width: 1),

          ),

        ),

        Container(

          width: 36, height: 48 * (1 - hunger),

          decoration: BoxDecoration(

            color: color,

            borderRadius: const BorderRadius.only(

                bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),

          ),

        ),

        Positioned(top: 2, child: Text(emoji, style: const TextStyle(fontSize: 16))),

      ],

    );

  }



  double _getHungerLevel(SourdoughStarter s) {

    final interval = s.fridgeMode 

        ? const Duration(days: 6) 

        : (s.temperature < 18 ? const Duration(hours: 36) : (s.temperature < 22 ? const Duration(hours: 24) : (s.temperature < 25 ? const Duration(hours: 16) : const Duration(hours: 12))));

    final sinceFed = DateTime.now().difference(s.lastFed);

    return min(1.0, sinceFed.inSeconds / interval.inSeconds);

  }



  String _timeUntilNextFeed(SourdoughStarter s) {

    final interval = s.fridgeMode 

        ? const Duration(days: 6) 

        : (s.temperature < 18 ? const Duration(hours: 36) : (s.temperature < 22 ? const Duration(hours: 24) : (s.temperature < 25 ? const Duration(hours: 16) : const Duration(hours: 12))));

    final next = s.lastFed.add(interval);

    final diff = next.difference(DateTime.now());

    if (diff.isNegative || diff.inMinutes <= 0) return "jetzt";

    if (diff.inHours >= 24) {

      final days = diff.inDays;

      return "$days Tag${days > 1 ? 'e' : ''}";

    }

    if (diff.inHours >= 1) {

      return "${diff.inHours} h";

    }

    return "${diff.inMinutes} min";

  }



  Map<String, dynamic> _getStatus(SourdoughStarter s) {

    final hunger = _getHungerLevel(s);

    if (hunger < 0.7) return {"label": "Aktiv", "emoji": "🌱", "color": const Color(0xFF7A8B6F), "text": "Starter ist vital!"};

    if (hunger < 1.0) return {"label": "Hungrig", "emoji": "😋", "color": Colors.orange, "text": "Zeit zu füttern!"};

    return {"label": "Schlapp", "emoji": "🥶", "color": Colors.red, "text": "Braucht dringend Pflege!"};

  }



  String _formatDateTime(DateTime dt) {

    final now = DateTime.now();

    final timeStr = "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";

    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) return "Heute, $timeStr Uhr";

    return "${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}. ${timeStr} Uhr";

  }



  Widget _buildQuickActionsModern() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Row(

        children: [

          Expanded(

            child: ElevatedButton(

              onPressed: () => widget.onNavigateToTab(3),

              style: ElevatedButton.styleFrom(

                backgroundColor: const Color(0xFF7A4A32),

                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),

                elevation: 8,

                padding: const EdgeInsets.symmetric(vertical: 20),

              ),

              child: Column(

                children: const [

                  Icon(Icons.bakery_dining_outlined, size: 32),

                  SizedBox(height: 6),

                  Text("Füttern", style: TextStyle(fontSize: 16)),

                ],

              ),

            ),

          ),

          const SizedBox(width: 18),

          Expanded(

            child: ElevatedButton(

              onPressed: () => widget.onNavigateToTab(2),

              style: ElevatedButton.styleFrom(

                backgroundColor: Colors.white,

                foregroundColor: const Color(0xFF7A4A32),

                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),

                side: const BorderSide(color: Color(0xFF7A4A32)),

                elevation: 8,

                padding: const EdgeInsets.symmetric(vertical: 20),

              ),

              child: Column(

                children: const [

                  Icon(Icons.calculate_outlined, size: 32),

                  SizedBox(height: 6),

                  Text("Rechner", style: TextStyle(fontSize: 16)),

                ],

              ),

            ),

          ),

        ],

      ),

    );

  }



  Widget _buildRemindersModern() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Card(

        elevation: 4,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        color: const Color(0xFFFFF3CD),

        child: Padding(

          padding: const EdgeInsets.all(18),

          child: Row(

            children: const [

              Icon(Icons.notifications_active, color: Color(0xFF7A4A32), size: 28),

              SizedBox(width: 12),

              Expanded(child: Text("Erinnerung: Check heute dein Anstellgut!", style: TextStyle(fontSize: 15))),

            ],

          ),

        ),

      ),

    );

  }



  Widget _buildMotivationModern() {

    return Padding(

      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Card(

        elevation: 4,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        color: const Color(0xFFE8D8CF),

        child: Padding(

          padding: const EdgeInsets.all(18),

          child: Row(

            children: const [

              Icon(Icons.emoji_emotions, color: Color(0xFF7A4A32), size: 28),

              SizedBox(width: 12),

              Expanded(child: Text("Ein gut gepflegter Starter macht das beste Brot!", style: TextStyle(fontSize: 15))),

            ],

          ),

        ),

      ),

    );

  }

}