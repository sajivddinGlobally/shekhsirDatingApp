import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart';
import 'package:shekhdate/screen/login&signup/uploadImage.page.dart';

class QualitiesPAge extends ConsumerStatefulWidget {
  const QualitiesPAge({super.key});

  @override
  ConsumerState<QualitiesPAge> createState() => _QualitiesPAgeState();
}

class _QualitiesPAgeState extends ConsumerState<QualitiesPAge> {
  final Color primaryColor = const Color(0xFFD44C54);
  final Color borderColor = Colors.grey.shade300;

  final List<String> allInterests = [
    "🎵 Music",
    "🎤 Singing",
    "💃 Dancing",
    "🎸 Playing Instruments",
    "🎶 Concerts",
    "🎨 Art",
    "🖌️ Painting",
    "📸 Photography",
    "🎬 Filmmaking",
    "✍️ Writing",
    "📝 Poetry",
    "🎭 Acting",
    "🎟️ Theatre",
    "🎨 Design",
    "👗 Fashion",
    "💄 Makeup",
    "📸 Modeling",

    "🏋️‍♂️ Gym",
    "🧘‍♀️ Yoga",
    "🏃‍♂️ Running",
    "🚴‍♀️ Cycling",
    "🏊‍♀️ Swimming",
    "⚽ Football",
    "🏏 Cricket",
    "🏸 Badminton",
    "🥾 Trekking",
    "⛰️ Hiking",
    "🥋 Martial Arts",
    "💃 Zumba",
    "🧘 Pilates",
    "🪂 Adventure Sports",

    "✈️ Traveling",
    "🚗 Road Trips",
    "🏕️ Camping",
    "🏖️ Beach Vacations",
    "🏔️ Mountain Trips",
    "🎒 Backpacking",
    "🌎 Exploring Cultures",
    "🍱 Food Tourism",

    "👨‍🍳 Cooking",
    "🍰 Baking",
    "☕ Coffee",
    "🫖 Tea",
    "🍢 Street Food",
    "🍽️ Fine Dining",
    "🥗 Vegan Lifestyle",
    "🍷 Wine Tasting",
    "🍸 Mixology",

    "🎬 Movies",
    "📺 Web Series",
    "🍿 Anime",
    "💞 K-Dramas",
    "🎮 Gaming",
    "🎲 Board Games",
    "🎧 Podcasts",
    "😂 Stand-up Comedy",
    "📚 Reading",
    "📖 Comics",
    "🔮 Astrology",

    "💻 Technology",
    "👨‍💻 Coding",
    "🤖 AI & Machine Learning",
    "💰 Finance",
    "🚀 Entrepreneurship",
    "🏢 Startups",
    "📈 Marketing",
    "💸 Investing",
    "🌱 Self-Improvement",
    "🎓 Education",

    "🧘 Meditation",
    "🕯️ Mindfulness",
    "🪷 Spirituality",
    "🌿 Sustainability",
    "🧳 Minimalism",
    "🤝 Volunteering",
    "🐶 Pet Lover",
    "🪴 Plant Lover",
    "♈ Zodiac & Astrology",
    "✊ Social Causes",

    "👫 Friends",
    "👨‍👩‍👧 Family Time",
    "🗣️ Socializing",
    "🎉 Parties",
    "🌃 Nightlife",
    "🎊 Festivals",
    "🎭 Cultural Events",
    "💬 Networking",

    "🎥 Content Creation",
    "📱 Influencing",
    "📝 Blogging",
    "📹 Vlogging",
    "📸 Photography",
    "🎮 Streaming",
    "🏆 E-sports",
    "🪙 Crypto & NFTs",

    "📦 Collecting",
    "✂️ DIY Crafts",
    "🏡 Home Decor",
    "🏍️ Cars & Bikes",
    "🐕 Pets",
    "👕 Fashion Styling",
    "🧴 Skincare",
    "🖋️ Tattoo Art",
    "🌌 Astrophotography",
    "🗣️ Language Learning",
  ];

  Set<String> selectedInterests = {"🎵 Music", "🎤 Singing", "💃 Dancing"};
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    List<String> filteredInterests = allInterests
        .where(
          (interest) =>
              interest.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      border: Border.all(color: borderColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.arrow_back, color: primaryColor),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      "Skip",
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              // Title
              const Text(
                "Your Qualities",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                "Select a few of your interests and let everyone know what you’re passionate about.",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              // 🔍 Search Field
              TextField(
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: "Search interests...",
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Interests Grid (Scrollable)
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: filteredInterests.map((interest) {
                      final bool isSelected = selectedInterests.contains(
                        interest,
                      );
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedInterests.remove(interest);
                            } else {
                              selectedInterests.add(interest);
                            }
                          });
                        },
                        child: Container(
                          width: (MediaQuery.of(context).size.width - 72) / 2,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isSelected ? primaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: borderColor),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              interest,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () {
                    if (selectedInterests.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select at least one quality."),
                        ),
                      );
                      return;
                    } else {
                      ref
                          .read(userProvider.notifier)
                          .updateQualities(selectedInterests.toList());
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => UploadPhotosPage(),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
