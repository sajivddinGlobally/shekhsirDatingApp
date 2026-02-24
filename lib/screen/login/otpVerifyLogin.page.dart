import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:shekhdate/screen/home/home.page.dart';
import 'package:shekhdate/screen/login&signup/profileDetails.page.dart';
import 'package:shekhdate/screen/login/service/auth_service.dart';



class OtpVerificationPageLogin extends StatefulWidget {
  final String mobile;

  const OtpVerificationPageLogin({Key? key, required this.mobile}) : super(key: key);

  @override
  State<OtpVerificationPageLogin> createState() => _OtpVerificationPageLoginState();
}

class _OtpVerificationPageLoginState extends State<OtpVerificationPageLogin> {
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
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pinController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String value) {
    if (value == 'back') {
      if (_pinController.text.isNotEmpty) {
        _pinController.text =
            _pinController.text.substring(0, _pinController.text.length - 1);
      }
    } else if (_pinController.text.length < 4) {
      _pinController.text += value;

      if (_pinController.text.length == 4) {
        _onOtpComplete(_pinController.text);
      }
    }
    setState(() {});
  }

  // ✅ VERIFY OTP API
  void _onOtpComplete(String otp) async {
    try {
      await AuthService.verifyOtp(
        mobile: widget.mobile,
        otp: otp,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DiscoverScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      _pinController.clear();
      setState(() {});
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

              Text(
                "00:${_seconds.toString().padLeft(2, '0')}",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Type the verification code\nwe’ve sent you",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Colors.black.withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 40),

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

              TextButton(
                onPressed: () async {
                  if (_seconds == 0) {
                    await AuthService.sendOtp(widget.mobile);
                    startTimer();
                  }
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
                ),
              ),
      ),
    );
  }
}