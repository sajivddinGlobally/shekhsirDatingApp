import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shekhdate/config/api.base.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;
  final String otherUser; // user2 id (ObjectId string)
  final String profilePic;
  final String otherUserName;

  const ChatPage({
    Key? key,
    required this.conversationId,
    required this.otherUser,
    required this.profilePic,
    required this.otherUserName,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> messages = [];

  final TextEditingController _msgCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchChatHistory();
  }

  // ============================
  // FETCH CHAT HISTORY API
  // ============================
  Future<void> fetchChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");

      final response = await http.get(
        Uri.parse("$baseUrl/chats/history/${widget.otherUser}"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 200) {
        setState(() {
          messages =
              List<Map<String, dynamic>>.from(decoded["chat"]);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Chat history error: $e");
      setState(() => isLoading = false);
    }
  }

  // ============================
  // FORMAT TIME
  // ============================
  String formatTime(String iso) {
    final dt = DateTime.parse(iso);
    return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ================= APP BAR =================
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundImage: NetworkImage(widget.profilePic),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherUserName,
                  style: GoogleFonts.poppins(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Online",
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.more_vert, color: Colors.black, size: 26),
          ),
        ],
      ),

      // ================= BODY =================
      body: Column(
        children: [
          const Divider(thickness: 1, height: 1, color: Color(0xfff0f0f0)),

          // ================= MESSAGES =================
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildMessageBubble(
                          text: msg["message"],
                          isMe: msg["is_me"],
                          time: formatTime(msg["timestamp"]),
                        ),
                      );
                    },
                  ),
          ),

          // ================= INPUT BAR =================
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xfff7f7f7),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: InputDecoration(
                        hintText: "Your message",
                        hintStyle:
                            GoogleFonts.poppins(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xfff7f7f7),
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.mic, color: Colors.redAccent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= MESSAGE BUBBLE =================
  Widget _buildMessageBubble({
    required String text,
    required bool isMe,
    required String time,
  }) {
    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isMe
                  ? Colors.grey[200]
                  : const Color(0xffffefef),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft:
                    Radius.circular(isMe ? 18 : 4),
                bottomRight:
                    Radius.circular(isMe ? 4 : 18),
              ),
            ),
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.grey),
              ),
              if (isMe)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.done_all,
                      color: Colors.redAccent, size: 16),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
