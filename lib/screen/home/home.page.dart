import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shekhdate/config/api.base.dart';
import 'package:swipe_cards/swipe_cards.dart';

import 'package:shekhdate/screen/ecom/home/ecomHome.page.dart';
import 'package:shekhdate/screen/matches/userMaatches.page.dart';
import 'package:shekhdate/screen/message/message.page.dart';
import 'package:shekhdate/screen/myprofle/myprofile.page.dart';
import 'package:shekhdate/screen/userProfile/userProfile.page.dart';

/// ======================
/// DISCOVER SCREEN
/// ======================
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final pages = const [
    HomePage(),
    MatchesPage(),
    MessagesPage(),
    MyProfilePage(),
  ];

  int pageIndex = 0;
  final Color primaryColor = const Color(0xFFD44C54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: pages[pageIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: pageIndex,
        elevation: 0,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.view_carousel), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
        onTap: (index) {
          setState(() => pageIndex = index);
        },
      ),
    );
  }
}

/// ======================
/// HOME PAGE (SWIPE)
/// ======================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color primaryColor = const Color(0xFFD44C54);

  late MatchEngine _matchEngine;
  List<SwipeItem> _swipeItems = [];
  List<Map<String, dynamic>> users = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMatches();
  }

  /// ======================
  /// FETCH MATCH USERS (EXISTING API)
  /// ======================
  Future<void> fetchMatches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("$baseUrl/user/match-users/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200) {
        users = List<Map<String, dynamic>>.from(decoded["data"]);
        _initSwipeCards();
      }
    } catch (e) {
      debugPrint("Fetch matches error: $e");
    }

    setState(() => isLoading = false);
  }

  /// ======================
  /// INIT SWIPE ENGINE
  /// ======================
  void _initSwipeCards() {
    _swipeItems = users.map((user) {
      final targetUserUuid = user["uuid"];

      return SwipeItem(
        content: user,

        /// ❤️ ACCEPT
        likeAction: () {
          sendDecision(targetUserUuid, "accept");
        },

        /// ❌ DENIED
        nopeAction: () {
          sendDecision(targetUserUuid, "denied");
        },

        /// ⭐ SUPERLIKE (ACCEPT)
        superlikeAction: () {
          sendDecision(targetUserUuid, "accept");
        },
      );
    }).toList();

    _matchEngine = MatchEngine(swipeItems: _swipeItems);
  }

  /// ======================
  /// NEW ADD-ON API
  /// POST /user/make-decision/
  /// ======================
  Future<void> sendDecision(String targetUserId, String decision) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      await http.post(
        Uri.parse("$baseUrl/user/make-decision/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "target_user_id": targetUserId,
          "decision": decision,
        }),
      );

      log("Decision sent → $decision for $targetUserId");
    } catch (e) {
      debugPrint("Decision API error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (users.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No matches found")),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          /// ---------- TOP BAR ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text(
                      "Discover",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Nearby",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                _roundIcon(),
              ],
            ),
          ),

          /// ---------- SWIPE CARDS ----------
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: SwipeCards(
                matchEngine: _matchEngine,
                itemBuilder: (context, index) {
                  return _buildProfileCard(users[index]);
                },
                onStackFinished: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("No more profiles")),
                  );
                },
                upSwipeAllowed: false,
                fillSpace: true,
              ),
            ),
          ),

          /// ---------- ACTION BUTTONS ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _actionButton(Icons.close, Colors.white, Colors.black, () {
                  _matchEngine.currentItem?.nope();
                }),
                _actionButton(Icons.favorite, primaryColor, Colors.white, () {
                  _matchEngine.currentItem?.like();
                }, size: 76),
                _actionButton(Icons.star, Colors.white, Colors.black, () {
                  _matchEngine.currentItem?.superLike();
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ======================
  /// PROFILE CARD
  /// ======================
  Widget _buildProfileCard(Map<String, dynamic> user) {
    final imageUrl =
        (user["profilePicture"] != null && user["profilePicture"].isNotEmpty)
            ? user["profilePicture"][0]
            : "https://via.placeholder.com/400";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfilePage(id: user["_id"]),
          ),
        );
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              "$baseUrl$imageUrl",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(20)),
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${user['fullName']}, ${user['age']}",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user["location_city"] ?? "",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ======================
  /// UI HELPERS
  /// ======================
  Widget _actionButton(
    IconData icon,
    Color bg,
    Color iconColor,
    VoidCallback onTap, {
    double size = 62,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 30),
      ),
    );
  }

  Widget _roundIcon() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const EcomHome()),
        );
      },
      child: Container(
        height: 44,
        width: 90,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            "Gifts ❤️",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
