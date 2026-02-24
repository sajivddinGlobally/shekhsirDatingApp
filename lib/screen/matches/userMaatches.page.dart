import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/userProfile/userProfile.page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({Key? key}) : super(key: key);

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool isLoadingReceived = true;
  bool isLoadingSent = true;

  List<Map<String, dynamic>> receivedMatches = [];
  List<Map<String, dynamic>> sentMatches = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    fetchReceivedMatches();
    fetchSentMatches();
  }

  // =========================
  // RECEIVED REQUESTS
  // =========================
  Future<void> fetchReceivedMatches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("$baseUrl/user/who-accepted-me/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200) {
        receivedMatches =
            List<Map<String, dynamic>>.from(decoded["data"]);
      }
    } catch (e) {
      debugPrint("Received matches error: $e");
    }

    setState(() => isLoadingReceived = false);
  }

  // =========================
  // SENT REQUESTS
  // =========================
  Future<void> fetchSentMatches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("$baseUrl/user/accepted-users/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200 && decoded["data"] != null) {
        sentMatches = List<Map<String, dynamic>>.from(decoded["data"]);
      }
    } catch (e) {
      debugPrint("Sent matches error: $e");
    }

    setState(() => isLoadingSent = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                "Matches",
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ================= TABS =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.redAccent,
                labelColor: Colors.redAccent,
                unselectedLabelColor: Colors.grey,
                labelStyle: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: "Received"),
                  Tab(text: "Sent"),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ================= TAB CONTENT =================
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTabContent(
                    isLoadingReceived,
                    receivedMatches,
                    "No one has liked you yet 😔",
                  ),
                  _buildTabContent(
                    isLoadingSent,
                    sentMatches,
                    "You haven't liked anyone yet 🙂",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // TAB CONTENT
  // =========================
  Widget _buildTabContent(
    bool isLoading,
    List<Map<String, dynamic>> data,
    String emptyText,
  ) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (data.isEmpty) {
      return Center(
        child: Text(
          emptyText,
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      itemCount: data.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (_, index) {
        final item = data[index];
        final images =
            List<String>.from(item["profilePicture"] ?? []);
        final imageUrl = images.isNotEmpty
            ? images.first
            : "https://via.placeholder.com/300";

        return _buildProfileCard(
          item["fullName"] ?? "",
          item["age"] ?? "",
          imageUrl,
          item["_id"],
        );
      },
    );
  }

  // =========================
  // PROFILE CARD
  // =========================
  Widget _buildProfileCard(
      String name, String age, String imageUrl, String id) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfilePage(id: id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage("$baseUrl$imageUrl"),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.transparent,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$name, $age",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.close, color: Colors.white, size: 24),
                    Icon(Icons.favorite, color: Colors.white, size: 24),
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
