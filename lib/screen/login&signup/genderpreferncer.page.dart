import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shekhdate/screen/login&signup/intrest.page.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart' show userProvider;

class GenderPreferncePage extends StatelessWidget {
  const GenderPreferncePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenderSelectionPage();
  }
}

class GenderSelectionPage extends ConsumerStatefulWidget {
  const GenderSelectionPage({super.key});

  @override
  ConsumerState<GenderSelectionPage> createState() => _GenderSelectionPageState();
}

class _GenderSelectionPageState extends ConsumerState<GenderSelectionPage> {
  String? selectedGender = "";

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFFD44C54); // red from screenshot
    final Color borderColor = Colors.grey.shade300;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row (Back + Skip)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                   onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.arrow_back, color: primaryColor),
                    ),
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
              const SizedBox(height: 48),

              // Heading
              Text(
                "I want to date \n${selectedGender ?? "a"}",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
              Text("Select your genderpreference",
                  style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 32),

              // Gender Options
              GestureDetector(
                onTap: () => setState(() => selectedGender = "Woman"),
                child: genderOption(
                  "Woman",
                  primaryColor,
                  borderColor,
                  selected: selectedGender == "Woman" ? true : false,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => setState(() => selectedGender = "Man"),
                child: genderOption(
                  "Man",
                  primaryColor,
                  borderColor,
                  selected: selectedGender == "Man" ? true : false,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => setState(() => selectedGender = "Agender"),
                child: genderOption(
                  "Agender",
                  primaryColor,
                  borderColor,
                  selected: selectedGender == "Agender" ? true : false,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => setState(() => selectedGender = "Bigender"),
                child: genderOption(
                  "Bigender",
                  primaryColor,
                  borderColor,
                  selected: selectedGender == "Bigender" ? true : false,
                ),
              ),
              const Spacer(),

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
                    if (selectedGender != null && selectedGender!.isNotEmpty) {
                      ref.read(userProvider.notifier).updateSexualOrientation(selectedGender!);
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const InterestsPage()));
                    }else{
                      // Show a snackbar or dialog to select a gender preference
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select a gender preference"),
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

  Widget genderOption(
    String text,
    Color primaryColor,
    Color borderColor, {
    bool selected = false,
  }) {
    return GestureDetector(
      onTap: () => setState(() => selectedGender = text),
      child: Container(
        width: double.infinity,
        height: 64,
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 18,
                  color: selected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(Icons.check, color: selected ? Colors.white : Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget chooseAnotherOption(Color borderColor) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Choose another",
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }
}
