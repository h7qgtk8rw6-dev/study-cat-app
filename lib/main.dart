import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() => runApp(CatStudyApp());

class CatStudyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange, fontFamily: 'Courier'),
      home: MasterController(),
    );
  }
}

class MasterController extends StatefulWidget {
  @override
  _MasterControllerState createState() => _MasterControllerState();
}

class _MasterControllerState extends State<MasterController> {
  // --- APP STATE ---
  int coins = 50;
  int streak = 1;
  int minutesToday = 0;
  int dailyGoal = 30;
  List<String> inventory = ["Old Box"];
  List<String> wishlist = [];
  List<Map<String, String>> wrongAnswers = [];
  int _currentIndex = 0;

  // --- REWARD LOGIC ---
  void addCoins(int amount) {
    setState(() {
      coins += amount;
      minutesToday += 10; // Simulating 10 mins per task
    });
  }

  void openMysteryBox() {
    final random = Random();
    int drop = 5 + random.nextInt(21); // 5-25 coins
    String msg = "You found $drop coins!";
    
    // Wishlist Bias Logic
    if (wishlist.isNotEmpty && random.nextDouble() > 0.7) {
      String item = wishlist[random.nextInt(wishlist.length)];
      inventory.add(item);
      msg += "\nRARE DROP: You got your wishlisted $item!";
    }

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text("🎁 Mystery Box"),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text("Nice!"))],
      ),
    );
    setState(() => coins += drop);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(coins: coins, streak: streak, minutes: minutesToday, goal: dailyGoal, inventory: inventory),
      StudyScreen(onComplete: (c) => addCoins(c), onWrong: (q, a) => wrongAnswers.add({"q": q, "a": a})),
      ShopScreen(coins: coins, wishlist: wishlist, onBuy: (price, item) => setState(() { coins -= price; inventory.add(item); })),
      StatsScreen(streak: streak, coins: coins, wrongCount: wrongAnswers.length),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Study'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.query_stats), label: 'Stats'),
        ],
      ),
    );
  }
}

// --- SCREEN 1: HOME ---
class HomeScreen extends StatelessWidget {
  final int coins, streak, minutes, goal;
  final List<String> inventory;
  HomeScreen({required this.coins, required this.streak, required this.minutes, required this.goal, required this.inventory});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("🔥 $streak Day Streak!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 150, height: 150, child: CircularProgressIndicator(value: minutes / goal, strokeWidth: 12)),
            Text("${(minutes/goal * 100).toInt()}%", style: TextStyle(fontSize: 24)),
          ],
        ),
        SizedBox(height: 30),
        Container(
          height: 200,
          width: 300,
          decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("🐱", style: TextStyle(fontSize: 80)),
              Text("Items: ${inventory.join(', ')}"),
            ],
          ),
        ),
        Padding(padding: EdgeInsets.all(20), child: Text("💰 Coins: $coins", style: TextStyle(fontSize: 20))),
      ],
    );
  }
}

// --- SCREEN 2: STUDY & QUIZ ---
class StudyScreen extends StatefulWidget {
  final Function(int) onComplete;
  final Function(String, String) onWrong;
  StudyScreen({required this.onComplete, required this.onWrong});

  @override
  _StudyScreenState createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _seconds = 10;
  Timer? _timer;
  bool _isRunning = false;

  void startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (_seconds > 0) setState(() => _seconds--);
      else {
        t.cancel();
        widget.onComplete(25);
        _showQuiz();
      }
    });
  }

  void _showQuiz() {
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text("Daily Quiz!"),
      content: Text("What is the capital of France?"),
      actions: [
        TextButton(onPressed: () { widget.onWrong("France Capital", "Paris"); Navigator.pop(c); }, child: Text("London")),
        TextButton(onPressed: () { widget.onComplete(10); Navigator.pop(c); }, child: Text("Paris")),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("$_seconds", style: TextStyle(fontSize: 100, color: Colors.orange)),
          Text(_isRunning ? "Apps are Locked! Focus..." : "Ready to study?"),
          SizedBox(height: 20),
          ElevatedButton(onPressed: _isRunning ? null : startTimer, child: Text("Start 10s Task")),
        ],
      ),
    );
  }
}

// --- SCREEN 3: SHOP & WISHLIST ---
class ShopScreen extends StatelessWidget {
  final int coins;
  final List<String> wishlist;
  final Function(int, String) onBuy;
  ShopScreen({required this.coins, required this.wishlist, required this.onBuy});

  final List<Map<String, dynamic>> items = [
    {"name": "Fancy Hat", "price": 40},
    {"name": "Cat Mansion", "price": 500},
    {"name": "Golden Yarn", "price": 100},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Cat Shop - 💰$coins")),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, i) => ListTile(
          title: Text(items[i]['name']),
          subtitle: Text("${items[i]['price']} Coins"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: Icon(Icons.favorite_border), onPressed: () => wishlist.add(items[i]['name'])),
              ElevatedButton(
                onPressed: coins >= items[i]['price'] ? () => onBuy(items[i]['price'], items[i]['name']) : null,
                child: Text("Buy"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SCREEN 4: STATS & AI CHAT ---
class StatsScreen extends StatelessWidget {
  final int streak, coins, wrongCount;
  StatsScreen({required this.streak, required this.coins, required this.wrongCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 50),
          Text("Weekly Stats", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Divider(),
          ListTile(leading: Icon(Icons.bolt), title: Text("Longest Streak: $streak Days")),
          ListTile(leading: Icon(Icons.money), title: Text("Total Earned: $coins")),
          ListTile(leading: Icon(Icons.error), title: Text("Mistakes to Review: $wrongCount")),
          Spacer(),
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                Text("🐱"),
                SizedBox(width: 10),
                Expanded(child: Text("AI Cat: 'You're doing great! Keep studying to get that Mansion!'")),
              ],
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
