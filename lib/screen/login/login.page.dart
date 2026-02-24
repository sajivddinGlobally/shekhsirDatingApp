import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shekhdate/screen/login&signup/mobileNumber.page.dart';
import 'package:shekhdate/screen/login/mobileNumber.page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 80),

                // --- App Title ---
                Text(
                  "Crushed",
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEA4C5E),
                  ),
                ),

                const SizedBox(height: 50),

                // --- Heading ---
                Text(
                  "Login to see your Crushes",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 40),

                // --- Continue with Email Button ---
                // SizedBox(
                //   width: double.infinity,
                //   height: 55,
                //   child: ElevatedButton(
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: const Color(0xFFEA4C5E),
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(18),
                //       ),
                //       elevation: 0,
                //     ),
                //     onPressed: () {},
                //     child: Text(
                //       "Continue with email",
                //       style: GoogleFonts.poppins(
                //         color: Colors.white,
                //         fontSize: 16,
                //         fontWeight: FontWeight.w500,
                //       ),
                //     ),
                //   ),
                // ),

                const SizedBox(height: 16),

                // --- Use Phone Number Button ---
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFEA4C5E),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const MobileNumberPageLogin()));
                    },
                    child: Text(
                      "Use phone number",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFEA4C5E),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // --- Divider with text ---
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: Colors.grey.shade300, thickness: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "or login with",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Colors.grey.shade300, thickness: 1),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // --- Social Buttons ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton(FontAwesomeIcons.facebookF),
                    const SizedBox(width: 20),
                    _socialButton(FontAwesomeIcons.google),
                    const SizedBox(width: 20),
                    _socialButton(FontAwesomeIcons.apple),
                  ],
                ),

                const SizedBox(height: 60),

                // --- Terms and Privacy ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Terms of use",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFEA4C5E),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 25),
                    Text(
                      "Privacy Policy",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFEA4C5E),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Social Button Widget ---
  Widget _socialButton(IconData icon) {
    return Container(
      width: 55,
      height: 55,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: Colors.black, size: 22),
    );
  }
}
