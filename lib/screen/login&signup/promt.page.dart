import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shekhdate/screen/login&signup/enableNotification.page.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart';

class PromptScreen extends ConsumerStatefulWidget {
  const PromptScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PromptScreen> createState() => _PromptScreenState();
}

class _PromptScreenState extends ConsumerState<PromptScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController firstPromptCtrl = TextEditingController();
  final TextEditingController secondPromptCtrl = TextEditingController();
  final TextEditingController thirdPromptCtrl = TextEditingController();

  int wordCount(String text) {
    return text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
  }

  String? validatePrompt(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    if (wordCount(value) > 50) {
      return 'Maximum 50 words allowed';
    }
    return null;
  }

  Widget promptField({
    required String hint,
    required TextEditingController controller,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: 4,
        validator: validatePrompt,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true, // 🔥 keyboard safe
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text("Skip", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    const Text(
                      "Tell us more about you",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Each answer can be up to 50 words",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 32),

                    promptField(
                      hint: "First Prompt",
                      controller: firstPromptCtrl,
                    ),
                    promptField(
                      hint: "Second Prompt",
                      controller: secondPromptCtrl,
                    ),
                    promptField(
                      hint: "Third Prompt",
                      controller: thirdPromptCtrl,
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD95363),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            ref
                                .read(userProvider.notifier)
                                .updateFirstPrompt(
                                    firstPromptCtrl.text.trim());
                            ref
                                .read(userProvider.notifier)
                                .updateSecondPrompt(
                                    secondPromptCtrl.text.trim());
                            ref
                                .read(userProvider.notifier)
                                .updateThirdPrompt(
                                    thirdPromptCtrl.text.trim());

                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) =>
                                    const EnableNotificationsScreen(),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
