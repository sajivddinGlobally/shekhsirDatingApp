import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/splash/splash.page.dart';
import 'package:shekhdate/screen/userProfile/profileGallery.page.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({super.key});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  bool isLoading = true;
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    fetchMyProfile();
  }

  // =========================
  // FETCH MY PROFILE
  // =========================
  Future<void> fetchMyProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("${baseUrl}/users/me"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200) {
        setState(() {
          user = decoded["data"];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("My profile error: $e");
      setState(() => isLoading = false);
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => const SplashPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Profile not found")),
      );
    }

    final List<String> images =
        List<String>.from(user!["profilePicture"] ?? []);
    final headerImage = images.isNotEmpty
        ? images.first
        : "https://via.placeholder.com/500";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- HEADER IMAGE ----------------
            SizedBox(
              width: double.infinity,
              height: 520,
              child: Image.network("${baseUrl}"+headerImage, fit: BoxFit.cover),
            ),

            const SizedBox(height: 20),

            // ---------------- NAME ----------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "${user!['fullName']}, ${user!['age']}",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                user!["gender"] ?? "",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ---------------- LOCATION ----------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: Colors.pink, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    "${user!['location_city']}, ${user!['location_state']}",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ---------------- ABOUT ----------------
            _sectionTitle("About"),
            _promptText(user!["firstPrompt"]),
            _promptText(user!["secondPrompt"]),
            _promptText(user!["thirdPrompt"]),

            const SizedBox(height: 25),

            // ---------------- INTERESTS ----------------
            if ((user!["interests"] ?? []).isNotEmpty) ...[
              _sectionTitle("Interests"),
              _chipWrap(user!["interests"], isQuality: false),
              const SizedBox(height: 25),
            ],

            // ---------------- QUALITIES ----------------
            if ((user!["qualities"] ?? []).isNotEmpty) ...[
              _sectionTitle("Qualities"),
              _chipWrap(user!["qualities"], isQuality: true),
              const SizedBox(height: 25),
            ],

            // ---------------- GALLERY ----------------
            _sectionTitle("Gallery"),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: GridView.builder(
                itemCount: images.length.clamp(0, 6),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProfileImageViewer(images: images),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        "${baseUrl}"+images[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            // ---------------- LOGOUT ----------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA4C5E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () => logout(context),
                  child: Text(
                    "Log Out",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =================== HELPERS ===================
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _promptText(String? text) {
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Text(
        "• $text",
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
      ),
    );
  }

  Widget _chipWrap(List items, {required bool isQuality}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map(
              (e) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isQuality
                      ? Colors.purple.shade50
                      : Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  e.toString(),
                  style: TextStyle(
                    color: isQuality
                        ? Colors.purple.shade400
                        : Colors.pink.shade400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
