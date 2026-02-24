import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:shekhdate/screen/login&signup/profileDetails.page.dart';

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({Key? key}) : super(key: key);

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController _pinController = TextEditingController();
  late Timer _timer;
  int _seconds = 60;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        _timer.cancel();
      } else {
        setState(() {
          _seconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pinController.dispose();
    super.dispose();
  }

  // --- Handle keypad input ---
  void _onKeyPressed(String value) {
    if (value == 'back') {
      if (_pinController.text.isNotEmpty) {
        setState(() {
          _pinController.text =
              _pinController.text.substring(0, _pinController.text.length - 1);
        });
      }
    } else if (_pinController.text.length < 4) {
      setState(() {
        _pinController.text += value;
      });

      // ✅ Trigger when OTP is fully entered
      if (_pinController.text.length == 4) {
        _onOtpComplete(_pinController.text);
      }
    }
  }

  // --- Handle OTP completion ---
  void _onOtpComplete(String otp) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // Example validation (you can replace this with API call)
    if (otp == "7200") {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ProfileDetailsPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP, try again")),
      );
      setState(() {
        _pinController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 65,
      height: 65,
      textStyle: GoogleFonts.poppins(
        fontSize: 22,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEA4C5E),
        borderRadius: BorderRadius.circular(14),
      ),
    );

    final emptyTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
      ),
      textStyle: GoogleFonts.poppins(
        fontSize: 22,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 25),

              // --- Back button ---
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFFEA4C5E),
                      size: 18,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // --- Timer ---
              Text(
                "00:${_seconds.toString().padLeft(2, '0')}",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 10),

              // --- Subtitle ---
              Text(
                "Type the verification code\nwe’ve sent you",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Colors.black.withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 40),

              // --- OTP boxes ---
              IgnorePointer(
                child: Pinput(
                  controller: _pinController,
                  length: 4,
                  defaultPinTheme: emptyTheme,
                  focusedPinTheme: defaultPinTheme,
                  submittedPinTheme: defaultPinTheme,
                  showCursor: false,
                  separatorBuilder: (index) => const SizedBox(width: 16),
                ),
              ),

              const SizedBox(height: 40),

              // --- Custom Number Keypad ---
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildKeypadRow(['1', '2', '3']),
                    _buildKeypadRow(['4', '5', '6']),
                    _buildKeypadRow(['7', '8', '9']),
                    _buildKeypadRow(['', '0', 'back']),
                  ],
                ),
              ),

              // --- Resend link ---
              TextButton(
                onPressed: () {
                  if (_seconds == 0) startTimer();
                },
                child: Text(
                  "Send again",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: const Color(0xFFEA4C5E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: keys.map((key) {
          if (key == '') {
            return const SizedBox(width: 70);
          } else if (key == 'back') {
            return _buildKey(
              icon: Icons.backspace_outlined,
              onTap: () => _onKeyPressed('back'),
            );
          } else {
            return _buildKey(
              label: key,
              onTap: () => _onKeyPressed(key),
            );
          }
        }).toList(),
      ),
    );
  }

  Widget _buildKey({String? label, IconData? icon, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 26, color: Colors.black)
            : Text(
                label!,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
      ),
    );
  }
}

// --- Example next page ---
