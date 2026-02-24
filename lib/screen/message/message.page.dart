import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/message/chat.page.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({Key? key}) : super(key: key);

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> inbox = [];

  @override
  void initState() {
    super.initState();
    fetchInbox();
  }

  // =========================
  // FETCH INBOX API
  // GET /chats/inbox
  // =========================
  Future<void> fetchInbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("$baseUrl/chats/inbox"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200) {
        inbox = List<Map<String, dynamic>>.from(decoded["inbox"]);
      }
    } catch (e) {
      debugPrint("Inbox error: $e");
    }

    setState(() => isLoading = false);
  }

  String formatTime(String iso) {
    final date = DateTime.parse(iso).toLocal();
    final diff = DateTime.now().difference(date);

    if (diff.inMinutes < 60) {
      return "${diff.inMinutes} min";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} hr";
    } else {
      return "${diff.inDays} d";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isTablet = width > 600;
        final isDesktop = width > 1000;

        final double horizontalPadding =
            isDesktop ? 100 : isTablet ? 40 : 20;

        final double titleFont = isTablet ? 36 : 32;
        final double subtitleFont = isTablet ? 18 : 16;
        final double avatarRadius = isTablet ? 32 : 28;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding, vertical: 10),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- HEADER ----------------
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Messages",
                            style: GoogleFonts.poppins(
                              fontSize: titleFont,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xfff7f7f7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.all(isTablet ? 12 : 8),
                          child: Icon(
                            Icons.filter_alt_outlined,
                            color: Colors.redAccent,
                            size: isTablet ? 28 : 24,
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 15),

                    // ---------------- SEARCH ----------------
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 20 : 16,
                          vertical: isTablet ? 12 : 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search,
                              color: Colors.grey,
                              size: isTablet ? 26 : 22),
                          const SizedBox(width: 10),
                          Text(
                            "Search",
                            style: GoogleFonts.poppins(
                                color: Colors.grey.shade500, fontSize: 15),
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ---------------- EMPTY ----------------
                    if (inbox.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 100),
                          child: Text(
                            "No conversations yet",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        separatorBuilder: (_, __) => Divider(
                          color: Colors.grey.shade200,
                          thickness: 1,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: inbox.length,
                        itemBuilder: (context, index) {
                          final item = inbox[index];
                          final other = item["other_user"];
                          final images =
                              List<String>.from(other["profilePick"] ?? []);
                          final avatar = images.isNotEmpty
                              ? "$baseUrl${images.first}"
                              : "https://via.placeholder.com/150";

                          return ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    otherUserName: other["name"],
                                    conversationId:
                                        item["conversation_id"],
                                    otherUser: other,
                                    profilePic: avatar,
                                  ),
                                ),
                              );
                            },
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: avatarRadius,
                              backgroundImage: NetworkImage(avatar),
                            ),
                            title: Text(
                              other["name"],
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 18 : 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                item["last_message"],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey.shade700,
                                  fontSize: isTablet ? 15 : 13.5,
                                ),
                              ),
                            ),
                            trailing: Text(
                              formatTime(item["timestamp"]),
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                                fontSize: isTablet ? 13 : 11.5,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
